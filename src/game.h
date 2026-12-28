// Addresses in THAW.exe 1.01 (reTHAWed.exe has the same code) and thin wrappers to call into the game.
// See NOTES.md for how each one was found.
#pragma once
#include <cstdint>

namespace game {

// Globals.
constexpr uintptr_t kGameNetManager = 0x008A37A8; // GameNet::Manager*
constexpr uintptr_t kSkateModule = 0x008A3B5C;    // Mdl::Skate* (+0x20 the career, +0x78 the goal manager)
constexpr uintptr_t kMemManager = 0x008A8BCC;     // Mem::Manager* (+0x118 the bottom-up heap's context)

// Functions.
constexpr uintptr_t kManagerInNetGame = 0x004A48C0;       // bool __thiscall GameNet::Manager::InNetGame()
constexpr uintptr_t kSkateIsMultiplayerGame = 0x0056DBF0; // bool __thiscall Mdl::Skate::IsMultiplayerGame()
constexpr uintptr_t kManagerGetMaxPlayers = 0x004A1E20;   // int __thiscall GetMaxPlayers()
constexpr uintptr_t kDeleteSkaterHeaps = 0x00626750;      // void __thiscall Mem::Manager::DeleteSkaterHeaps()
constexpr uintptr_t kGoalManagerWinGoal = 0x00560280;     // bool __thiscall CGoalManager::WinGoal(u32 name)
constexpr uintptr_t kGoalManagerHasWonGoal = 0x005612D0;  // bool __thiscall CGoalManager::HasWonGoal(u32 name)
constexpr uintptr_t kGameModeName = 0x0055A350;           // u32 __thiscall CGameMode::GetNameChecksum()
constexpr uintptr_t kRegisterCFunctions = 0x0040D180;     // void __cdecl (const {name, fn}*, u32 count)
constexpr uintptr_t kUpdateGameFlow = 0x0056D7B0;         // void __thiscall Mdl::Skate::UpdateGameFlow()

// Patch sites (all E8 calls).
constexpr uintptr_t kRegisterCFunctionsCall = 0x005A0C04; // NodeAr::Init, once at startup
constexpr uintptr_t kFrameCall = 0x0057FBBC;              // FrontEnd's logic task: UpdateGameFlow, every frame
constexpr uintptr_t kCleanupDeleteSkaterHeapsCall = 0x0059B676;
constexpr uintptr_t kJoinRequestGameModeCall = 0x00548225; // handle_join_request: in progress -> observer
constexpr uint32_t kNetLobby = 0x1C471C60;

// WinMain's "is the game running already" test: je over the block that shows the other window and exits.
constexpr uintptr_t kSingleInstanceJump = 0x0054407F;

struct CStruct {
    uint32_t head = 0;
    void* components = nullptr;
};
struct CScript;
using CFunc = bool(__cdecl*)(CStruct*, CScript*);
struct CFuncEntry {
    const char* name;
    CFunc function;
};

inline void* Deref(uintptr_t address) { return *reinterpret_cast<void**>(address); }
template <class R, class... A> R This(uintptr_t fn, void* self, A... args)
{
    return reinterpret_cast<R(__thiscall*)(void*, A...)>(fn)(self, args...);
}
template <class R, class... A> R Call(uintptr_t fn, A... args) { return reinterpret_cast<R(__cdecl*)(A...)>(fn)(args...); }

inline bool ManagerInNetGame() { return This<bool>(kManagerInNetGame, Deref(kGameNetManager)); }
inline void* Game() { return Deref(0x0074FB44); } // Game::CGame*
inline uint8_t* LocalSkater() { return This<uint8_t*>(0x004A0160, Game()); }
inline uint8_t* Skater(int index) { return This<uint8_t*>(0x004A0200, Game(), index); }
inline uint8_t* ObjectById(uint32_t id) { return Call<uint8_t*>(0x00432340, id); }
inline uint8_t* Component(void* object, uint32_t type) { return This<uint8_t*>(0x0042E8C0, object, type); }
// Obj::CCompositeObject: position, the position of the frame before, orientation, velocity, flags.
constexpr int kId = 0x18, kPos = 0x68, kOldPos = 0x78, kMatrix = 0x88, kVelocity = 0xC8, kFlags = 0x120;
constexpr uint32_t kFlagPaused = 1;
inline void* Career() { return *reinterpret_cast<void**>(static_cast<uint8_t*>(Deref(kSkateModule)) + 0x20); }
inline void* GoalManager() { return *reinterpret_cast<void**>(static_cast<uint8_t*>(Deref(kSkateModule)) + 0x78); }
inline CStruct* GoalManagerParams() // which goals are won, seen ... (what a save keeps)
{
    void* m = GoalManager();
    return m ? *reinterpret_cast<CStruct**>(static_cast<uint8_t*>(m) + 0x14) : nullptr;
}

inline uint32_t Checksum(const char* text) { return Call<uint32_t>(0x00401B00, text); }

// A parameter structure of our own; the game copies what it is given.
struct Params : CStruct {
    Params() = default;
    Params(const Params&) = delete;
    ~Params() { This<void>(0x00415420, this); } // CStruct::Clear
};
inline void Clear(CStruct* s) { This<void>(0x00415420, s); }
inline bool GetString(CStruct* s, uint32_t name, const char** out) { return This<bool>(0x004144F0, s, name, out, 0); }
inline bool GetInteger(CStruct* s, uint32_t name, int* out) { return This<bool>(0x00414590, s, name, out, 0); }
inline bool GetChecksum(CStruct* s, uint32_t name, uint32_t* out) { return This<bool>(0x004149C0, s, name, out, 0); }
inline bool GetStructure(CStruct* s, uint32_t name, CStruct** out) { return This<bool>(0x00414830, s, name, out, 0); }
inline void AddString(CStruct* s, uint32_t name, const char* v) { This<void>(0x00415B70, s, name, v); }
inline void AddInteger(CStruct* s, uint32_t name, int v) { This<void>(0x00415CA0, s, name, v); }
inline void AddFloat(CStruct* s, uint32_t name, float v) { This<void>(0x00415D50, s, name, v); }
inline void AddChecksum(CStruct* s, uint32_t name, uint32_t v) { This<void>(0x00415E00, s, name, v); }
inline void AddVector(CStruct* s, uint32_t name, float x, float y, float z) { This<void>(0x00415EB0, s, name, x, y, z); }
inline void AddStructure(CStruct* s, uint32_t name, const CStruct* v) { This<void>(0x00416AD0, s, name, v); }
inline void Append(CStruct* s, const CStruct* from) { This<void>(0x004169F0, s, from); }

inline uint32_t WriteToBuffer(CStruct* s, uint8_t* buffer, uint32_t size)
{
    return Call<uint32_t>(0x00418350, s, buffer, size, 0, static_cast<void*>(nullptr));
}
inline void ReadFromBuffer(CStruct* s, const uint8_t* buffer) { Call<const uint8_t*>(0x00418600, s, buffer); }

// A script symbol: type at +2 (7 script, 8 C function), value / function at +0xC. Null when there is none.
inline uint8_t* Symbol(uint32_t name) { return Call<uint8_t*>(0x00417080, name); }
// Not net-enabled, not permanent, but kept over level changes ("not session specific").
inline CScript* SpawnScript(uint32_t name, CStruct* params = nullptr)
{
    return Call<CScript*>(0x004132F0, name, params, 0u, static_cast<void*>(nullptr), -1, 0u, 0, 0, 1, 0);
}

// A .qb in memory; the name must not end in ".qb" (that means the old token format to the game).
// The game keeps using (and relocates) the buffer: it must stay.
inline void LoadQB(const char* name, uint8_t* buffer)
{
    void* mem = Deref(kMemManager);
    This<void>(0x006260B0, mem, *reinterpret_cast<void**>(static_cast<uint8_t*>(mem) + 0x118)); // PushContext
    Call<void>(0x0040CE40, name, buffer, 0);
    This<void>(0x006260E0, mem); // PopContext
}

} // namespace game
