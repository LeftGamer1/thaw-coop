#include "gamepad.h"

#include <cstdint>
#include <cstdlib>
#include <cstring>
#include <string>

#include "patch.h"

namespace gamepad {
namespace {

void (*g_log)(const char*, ...) = nullptr;

// XInput (xinput1_4 on Windows 8+, else 1_3 or 9_1_0), loaded when first needed.
struct PadState {
    DWORD packet;
    WORD buttons;
    BYTE leftTrigger, rightTrigger;
    SHORT lx, ly, rx, ry;
};
using GetStateFn = DWORD(WINAPI*)(DWORD, PadState*);
GetStateFn g_getState = nullptr;
constexpr WORD kUp = 0x0001, kDown = 0x0002, kLeft = 0x0004, kRight = 0x0008, kStart = 0x0010, kBack = 0x0020,
               kLeftStick = 0x0040, kRightStick = 0x0080, kLeftShoulder = 0x0100, kRightShoulder = 0x0200,
               kA = 0x1000, kB = 0x2000, kX = 0x4000, kY = 0x8000;

bool LoadXInput()
{
    static bool tried = false;
    if (!tried) {
        tried = true;
        for (const char* name : {"xinput1_4.dll", "xinput1_3.dll", "xinput9_1_0.dll"}) {
            if (HMODULE module = LoadLibraryA(name)) {
                g_getState = reinterpret_cast<GetStateFn>(GetProcAddress(module, "XInputGetState"));
                if (g_getState) {
                    g_log("gamepad: %s", name);
                    break;
                }
            }
        }
    }
    return g_getState != nullptr;
}

// The first connected pad's state (polled at most every 2 s while none is connected: a disconnected slot is slow).
bool FirstPad(PadState* out)
{
    static DWORD nextTry = 0;
    static int slot = -1;
    if (!LoadXInput())
        return false;
    if (slot >= 0 && g_getState(slot, out) == ERROR_SUCCESS)
        return true;
    if (slot >= 0) {
        g_log("gamepad: pad %d disconnected", slot);
        slot = -1;
    }
    if (GetTickCount() < nextTry)
        return false;
    nextTry = GetTickCount() + 2000;
    for (DWORD i = 0; i < 4; ++i) {
        if (g_getState(i, out) == ERROR_SUCCESS) {
            slot = static_cast<int>(i);
            g_log("gamepad: pad %d connected", slot);
            return true;
        }
    }
    return false;
}

PadState g_injected = {};
DWORD g_injectedUntil = 0;

// What THAW's pad code reads each frame (0x006B4C60 fills it from the keyboard and DirectInput bindings): the first
// Xbox's XINPUT_STATE, with pressures for the face buttons, the black and white buttons and the triggers.
struct XboxPad {
    DWORD packet;
    WORD buttons;
    BYTE a, b, x, y, black, white, leftTrigger, rightTrigger;
    SHORT lx, ly, rx, ry;
};

void MergeAxes(SHORT& gameX, SHORT& gameY, int x, int y, int deadZone)
{
    if (x * x + y * y < deadZone * deadZone)
        return;
    gameX = static_cast<SHORT>(x);
    gameY = static_cast<SHORT>(y);
}

using ReadPadFn = int(__cdecl*)(int, XboxPad*);
ReadPadFn g_readPad = nullptr;

bool InForeground()
{
    DWORD process = 0;
    GetWindowThreadProcessId(GetForegroundWindow(), &process);
    return process == GetCurrentProcessId();
}

int __cdecl ReadPadHook(int port, XboxPad* out)
{
    int result = g_readPad(port, out);
    if (port != 1 || !out)
        return result;
    PadState pad = {};
    if (GetTickCount() < g_injectedUntil)
        pad = g_injected;
    else if (!InForeground() || !FirstPad(&pad)) // (the game may run behind other windows)
        return result;
    out->buttons |= pad.buttons & (kUp | kDown | kLeft | kRight | kStart | kBack | kLeftStick | kRightStick);
    auto press = [](BYTE& to, bool down) { if (down) to = 0xFF; };
    press(out->a, pad.buttons & kA);
    press(out->b, pad.buttons & kB);
    press(out->x, pad.buttons & kX);
    press(out->y, pad.buttons & kY);
    press(out->white, pad.buttons & kLeftShoulder);
    press(out->black, pad.buttons & kRightShoulder);
    press(out->leftTrigger, pad.leftTrigger > 0x40);
    press(out->rightTrigger, pad.rightTrigger > 0x40);
    MergeAxes(out->lx, out->ly, pad.lx, pad.ly, 7849);
    MergeAxes(out->rx, out->ry, pad.rx, pad.ry, 8689);
    return result;
}

// IDirectInput8A::EnumDevices (slot 4): game controllers left out while an XInput pad is connected.
using EnumCallback = BOOL(CALLBACK*)(const void*, void*);
using EnumDevicesFn = HRESULT(WINAPI*)(void*, DWORD, EnumCallback, void*, DWORD);
EnumDevicesFn g_enumDevices = nullptr;
struct EnumContext {
    EnumCallback callback;
    void* ref;
};

BOOL CALLBACK FilterDevice(const void* instance, void* ref)
{
    auto* context = static_cast<EnumContext*>(ref);
    DWORD type = *reinterpret_cast<const DWORD*>(static_cast<const uint8_t*>(instance) + 36) & 0xFF; // dwDevType
    if (type >= 0x14 && type <= 0x18) { // joystick, gamepad, driving, flight, first person
        g_log("gamepad: a DirectInput game controller hidden from the game (read through XInput)");
        return TRUE; // DIENUM_CONTINUE
    }
    return context->callback(instance, context->ref);
}

HRESULT WINAPI EnumDevicesHook(void* input, DWORD type, EnumCallback callback, void* ref, DWORD flags)
{
    PadState pad;
    if (!callback || !FirstPad(&pad))
        return g_enumDevices(input, type, callback, ref, flags);
    EnumContext context = {callback, ref};
    return g_enumDevices(input, type, &FilterDevice, &context, flags);
}

} // namespace

bool Install(void (*log)(const char*, ...))
{
    g_log = log;
    const uint8_t prologue[] = {0x53, 0x55, 0x56, 0x57, 0x8B, 0x7C, 0x24, 0x14};
    if (!patch::Matches(0x006B4C60, prologue, sizeof(prologue)))
        return false;
    g_readPad = reinterpret_cast<ReadPadFn>(patch::Detour(0x006B4C60, sizeof(prologue), reinterpret_cast<void*>(&ReadPadHook)));
    return true;
}

void WrapDirectInput(void* directInput, void (*log)(const char*, ...))
{
    g_log = log; // (the game may make its DirectInput object before Install)
    if (!directInput)
        return;
    void** vtable = *static_cast<void***>(directInput);
    if (vtable[4] == reinterpret_cast<void*>(&EnumDevicesHook))
        return;
    g_enumDevices = reinterpret_cast<EnumDevicesFn>(vtable[4]);
    patch::WriteU32(reinterpret_cast<uintptr_t>(&vtable[4]), reinterpret_cast<uint32_t>(&EnumDevicesHook));
}

void Inject(const char* buttons, int ms)
{
    PadState pad = {};
    std::string all = buttons;
    size_t at = 0;
    while (at < all.size()) {
        size_t end = all.find_first_of(" ,+", at);
        std::string word = all.substr(at, end == std::string::npos ? std::string::npos : end - at);
        at = end == std::string::npos ? all.size() : end + 1;
        static const struct {
            const char* name;
            WORD bit;
        } names[] = {{"a", kA}, {"b", kB}, {"x", kX}, {"y", kY}, {"lb", kLeftShoulder}, {"rb", kRightShoulder},
                     {"back", kBack}, {"start", kStart}, {"ls", kLeftStick}, {"rs", kRightStick}, {"up", kUp},
                     {"down", kDown}, {"left", kLeft}, {"right", kRight}};
        for (const auto& n : names)
            if (word == n.name)
                pad.buttons |= n.bit;
        if (word == "lt")
            pad.leftTrigger = 255;
        if (word == "rt")
            pad.rightTrigger = 255;
        size_t eq = word.find('=');
        if (eq != std::string::npos) {
            double v = std::atof(word.c_str() + eq + 1);
            SHORT axis = static_cast<SHORT>(v >= 1 ? 32767 : v <= -1 ? -32768 : v * 32767);
            std::string key = word.substr(0, eq);
            if (key == "lx") pad.lx = axis;
            if (key == "ly") pad.ly = axis;
            if (key == "rx") pad.rx = axis;
            if (key == "ry") pad.ry = axis;
        }
    }
    if (!g_log)
        return; // not installed
    g_injected = pad;
    g_injectedUntil = GetTickCount() + static_cast<DWORD>(ms > 0 ? ms : 200);
    g_log("gamepad: test input '%s' for %d ms", buttons, ms);
}

} // namespace gamepad
