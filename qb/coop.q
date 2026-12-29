// Co-op scripts, compiled by tools/qbc.py into the DLL. They run in the game's own script engine.

script coop_message
    create_panel_message id = coop_status_msg text = <text> Pos = (320, 80) time = 4000
endscript

// Out of the running level: the game's own level change cleanup (it takes the panel, the cameras and the scripts
// down before their textures go), then the steps of spawned_chosen_host_game (net.q) with the story's game mode.
script coop_leave_current_game
    DisplayLoadingScreen freeze
    ProximCleanup
    cleanup_before_changing_level
    cleanup_before_loading_level preserve_skaters
    LeaveServer
    SetGameType career
    SetCurrentGameType
    // The Classic skater is the current one until a story is played: the model on this screen has to follow the switch.
    // The game knows which one the story has: THAW's its own, reTHAWed's THUG2 story the Classic one.
    load_pro_skater_get_current_skater_name
    load_pro_skater_get_desired_skater_profile_name
    if NOT ( <current_skater> = <desired_skater_profile_name> )
        change coop_new_look = 1
    endif
    SelectCurrentSkater Name = <desired_skater_profile_name>
    FlushDeadObjects
    InitSkaterHeaps
    InitNetMiscHeap
    SetNetworkMode LAN_MODE
endscript

coop_new_look = 0

// Which of reTHAWed's stories this game plays (plain THAW has only its own).
script coop_note_story
    if ScriptExists rtsm_is_thug2
        if rtsm_is_thug2
            CoopStory id = thug2
        else
            CoopStory id = thaw
        endif
    endif
endscript

// --- THUG2's story: chapters. The host's game moves on to the next one, the friend's shows the closing scenes too.
script coop_orig_GotoNextChapter
endscript
script GotoNextChapter
    if CoopInSession
        GetCurrentChapter
        if NOT CoopIsHost
            CoopLog 'client: the chapter is done, the host moves on'
            CoopSendSpawn call = coop_host_next_chapter params = { chapter_done = <Chapter> }
            return
        endif
        if ( coop_next_from = <Chapter> )
            return
        endif
        change coop_next_from = <Chapter>
        CoopLog 'host: next chapter'
        CoopSendSpawn call = coop_client_end_chapter
    endif
    coop_orig_GotoNextChapter <...>
endscript
coop_next_from = -1

script coop_host_next_chapter
    GetCurrentChapter
    if ( <Chapter> = <chapter_done> )
        GotoNextChapter
    endif
endscript

script coop_client_end_chapter
    exit_pause_menu
    dialog_box_exit
    coop_wait_for_scene
    EndCurrentChapter callback = nullscript
endscript

script coop_orig_loadcurrentchapter
endscript
script loadcurrentchapter
    change coop_next_from = -1
    if CoopInSession
        if NOT CoopIsHost
            return
        endif
        GetCurrentChapterInfo
        if LevelIs <level> // the next chapter is in the same level: nothing else tells the friend
            CoopSendCareer
            CoopSendSpawn call = coop_client_start_chapter
        endif
    endif
    coop_orig_loadcurrentchapter
endscript
script coop_client_start_chapter
    coop_wait_for_scene
    CoopLog 'client: next chapter'
    startcurrentchapter
endscript

script coop_level_runs
    if NOT ( coop_new_look = 1 )
        return
    endif
    change coop_new_look = 0
    coop_wait_for_scene
    RefreshSkaterModel skater = 0 profile = 0
    CoopLog 'the story skater is shown'
endscript

// A scene's scripts still use its people: a level change in the middle of one crashes the game.
script coop_wait_for_scene
    if IsTrue igc_playing
        coop_message text = 'Co-op: starts when this scene ends'
        begin
            if NOT IsTrue igc_playing
                break
            endif
            wait 10 gameframes
        repeat
        wait 30 gameframes
    endif
    if ( cutscene_is_playing = 1 )
        coop_message text = 'Co-op: starts when this scene ends'
        begin
            if ( cutscene_is_playing = 0 )
                break
            endif
            wait 10 gameframes
        repeat
        wait 60 gameframes
    endif
    // A level that is still loading would finish on top of ours (the main menu loads anew after its demo movie).
    if IsTrue is_changing_levels
        begin
            if NOT IsTrue is_changing_levels
                break
            endif
            wait 1 gameframe
        repeat
        wait 30 gameframes
    endif
endscript

script coop_host_start
    if CoopIsActive
        coop_message text = 'Co-op is already running'
        return
    endif
    if InFrontend
        if CoopInLobby
            CoopCloseLobby
            coop_message text = 'Co-op: closed'
            return
        endif
        if CoopOpenLobby
            coop_message text = 'Co-op is open: start or continue your story'
        else
            coop_message text = 'Co-op: the port is busy'
        endif
        return
    endif
    if CoopInLobby
        return
    endif
    if NOT GameModeEquals is_career
        coop_message text = 'Co-op works in Story mode'
        return
    endif
    coop_wait_for_scene
    GetCurrentLevel
    coop_host_open_level level = <level>
endscript

script coop_host_open_level
    coop_level = <level>
    CoopLog 'host: start'
    coop_note_story
    CoopSetRole 1
    coop_leave_current_game
    SetServerMode on
    StartServer
    SetJoinMode JOIN_MODE_PLAY
    JoinServer
    begin
        if JoinServerComplete
            break
        else
            wait 1
        endif
    repeat
    CoopLog 'host: server up, loading the level'
    changelevel level = <coop_level>
endscript

script coop_join_start
    if CoopIsActive
        coop_message text = 'Co-op is already running'
        return
    endif
    CoopLog 'client: start'
    coop_note_story
    killspawnedscript name = attract_mode_timer
    wait 10 gameframes
    CoopSetRole 2
    if NOT CoopConnect
        CoopSetRole 0
        coop_message text = 'Co-op: no answer from the host (host_address in coop.ini)'
        return
    endif
    coop_message text = 'Co-op: connected, waiting for the host to start'
    coop_join_wait
endscript

script coop_join_wait
    begin
        if CoopShouldJoin
            break
        endif
        if NOT CoopIsActive
            return
        endif
        if NOT CoopLinkUp
            CoopSetRole 0
            coop_message text = 'Co-op: the host closed the connection'
            return
        endif
        wait 1 gameframe
    repeat
    coop_wait_for_scene
    coop_leave_current_game
    SetServerMode Off
    SetJoinMode JOIN_MODE_PLAY
    CoopJoin
    CoopLog 'client: join sent'
    // The game asks to join with a single packet: again if it got lost.
    tries = 0
    begin
        frames = 0
        begin
            wait 1 gameframe
            if JoinServerComplete
                return
            endif
            if NOT CoopIsActive
                return
            endif
            frames = ( <frames> + 1 )
            if ( <frames> > 180 )
                break
            endif
        repeat
        tries = ( <tries> + 1 )
        if ( <tries> > 8 )
            break
        endif
        CoopLog 'client: no answer, asking to join again'
        ReattemptJoinServer
    repeat
endscript

script coop_goal_done_wait
    if GoalManager_GoalIsActive name = <goal_id>
        GoalManager_DeactivateGoal name = <goal_id>
    endif
    coop_message text = 'Done! Waiting for your friend to do it too'
endscript

script coop_peer_goal_done
    if GoalManager_GoalIsActive name = <goal_id>
        coop_message text = 'Your friend has done this goal - finish it too!'
    else
        coop_message text = 'Your friend has done a goal - your turn'
    endif
endscript

script coop_wrong_game
    coop_message text = 'Co-op: only one of you has reTHAWed'
endscript

// The friend started a goal: it starts here too, unless this player is busy or can't do it.
script coop_remote_start_goal
    if NOT GoalManager_GoalExists name = <goal_id>
        coop_message text = 'Your friend started a goal in another part of the city'
        return
    endif
    if GoalManager_GoalIsActive name = <goal_id>
        return
    endif
    if GoalManager_HasWonGoal name = <goal_id>
        return
    endif
    if CoopGoalWaiting goal_id = <goal_id>
        return
    endif
    if GoalManager_HasActiveGoals
        coop_message text = 'Your friend started a goal - finish yours first'
        return
    endif
    if IsTrue igc_playing
        return
    endif
    if ( coop_changing = 1 )
        return
    endif
    if NOT GoalManager_GoalInitialized name = <goal_id>
        GoalManager_InitializeGoal name = <goal_id>
    endif
    CoopLog 'goal: starting the friend goal here'
    GoalManager_DeactivateAllGoals force_all
    GoalManager_ActivateGoal name = <goal_id>
endscript

script coop_teleport
    if GoalManager_HasActiveGoals
        coop_message text = 'Co-op: no teleport during a goal'
        return
    endif
    if IsTrue igc_playing
        return
    endif
    if NOT CoopTeleportToFriend
        coop_message text = 'Co-op: your friend is not here'
    endif
endscript

script coop_friend_label
    pos = ( (1.0, 0.0) * <x> + (0.0, 1.0) * <y> )
    if NOT ScreenElementExists id = coop_friend_name
        SetScreenElementLock id = root_window Off
        CreateScreenElement {
            Type = TextElement
            parent = root_window
            id = coop_friend_name
            font = small
            text = <text>
            Pos = <pos>
            just = [ center bottom ]
            scale = 0.8
            rgba = [ 90 110 128 110 ]
            z_priority = 3
        }
    else
        SetScreenElementProps id = coop_friend_name text = <text> Pos = <pos>
    endif
endscript

script coop_friend_label_hide
    if ScreenElementExists id = coop_friend_name
        DestroyScreenElement id = coop_friend_name
    endif
endscript

script coop_spectate_on
    skater : DisablePlayerInput
    coop_message text = 'Watching your friend - press the key again to go back'
endscript

script coop_spectate_off
    kill_panel_message_if_it_exists id = coop_status_msg
    skater : EnablePlayerInput
endscript

script coop_chat
    if ScreenElementExists id = current_menu_anchor
        return
    endif
    if ScreenElementExists id = dialog_box_anchor
        return
    endif
    if ScreenElementExists id = goal_start_dialog
        return
    endif
    if ScreenElementExists id = keyboard_anchor
        return
    endif
    if IsTrue igc_playing
        return
    endif
    create_onscreen_keyboard {
        allow_cancel
        no_buttons
        Pos = (320, 260)
        keyboard_done_script = coop_chat_done
        keyboard_cancel_script = coop_chat_cancel
        display_text = 'ENTER MESSAGE: '
        keyboard_title = 'ENTER MESSAGE'
        min_length = 1
        max_length = 60
    }
endscript

script coop_chat_cancel
    destroy_onscreen_keyboard
endscript

script coop_chat_done
    GetTextElementString id = keyboard_current_string
    destroy_onscreen_keyboard
    CoopSendSpawn call = coop_chat_show params = { text = <string> }
    coop_chat_show text = <string> mine
endscript

script coop_chat_show
    if GotParam mine
        create_panel_message id = coop_chat_mine text = <text> Pos = (320, 360) time = 6000
    else
        create_panel_message id = coop_chat_theirs text = <text> Pos = (320, 335) time = 8000
    endif
    CoopLog <text>
endscript

script coop_client_saved_own
    coop_message text = 'Co-op: saved your own story, this one is kept by the host'
endscript

script coop_client_load_refused
    coop_message text = 'Co-op: leave co-op before you load a story'
endscript

script coop_close
    CoopSetRole 0
endscript

// Co-op ends for the host: the level again, for one player.
script coop_host_leave
    exit_pause_menu
    coop_message text = 'Co-op: closed, loading your story'
    frames = 0
    begin
        if NOT CoopLinkUp
            break
        endif
        if ( <frames> > 600 )
            break
        endif
        frames = ( <frames> + 1 )
        wait 1 gameframe
    repeat
    wait 30 gameframes
    coop_wait_for_scene
    GetCurrentLevel
    coop_level = <level>
    coop_leave_current_game
    CoopSetRole 0
    SetNetworkMode
    SetServerMode on
    StartServer
    SetJoinMode JOIN_MODE_PLAY
    JoinServer
    begin
        if JoinServerComplete
            break
        else
            wait 1
        endif
    repeat
    CoopLog 'host: single player again'
    changelevel level = <coop_level>
endscript

// The friend's way out. Not quit_network_game: it leaves the server first, and the new skater it gets there makes the
// zones stream while the level is being taken down.
script coop_client_to_menu
    exit_pause_menu
    dialog_box_exit
    coop_wait_for_scene
    coop_leave_current_game
    CoopSetRole 0
    SetNetworkMode
    SetServerMode on
    StartServer
    SetJoinMode JOIN_MODE_PLAY
    JoinServer
    begin
        if JoinServerComplete
            break
        else
            wait 1
        endif
    repeat
    CoopLog 'client: to the main menu'
    changelevel level = load_z_mainmenu
    wait 120 gameframes
    coop_message text = <text>
endscript

script coop_client_leave
    coop_client_to_menu text = 'Co-op: you left, your own story is back'
endscript

script coop_client_host_gone
    coop_client_to_menu text = 'Co-op: the host is gone'
endscript

// The game's own scripts, wrapped: `coop_orig_X` gets the code of the game's X (src/main.cpp, kWrappedScripts).
script coop_orig_goal_accept_trigger
endscript
script goal_accept_trigger
    if CoopGoalWaiting goal_id = <goal_id>
        speech_box_exit anchor_id = goal_start_dialog
        coop_message text = 'You have done this goal - your friend has to do it too'
        return
    endif
    coop_orig_goal_accept_trigger <...>
endscript

// The game's scene player has no guard: a second scene on top of the first makes a second igc_anchor and the game
// crashes when both are taken down. With two players that happens (both start a goal at once): one after the other.
script coop_orig_PlayIGCScene
endscript
script PlayIGCScene
    if IsTrue igc_playing
        CoopLog 'scene: another one is playing, waiting for it'
        frames = 0
        begin
            wait 1 gameframe
            if NOT IsTrue igc_playing
                break
            endif
            frames = ( <frames> + 1 )
            if ( <frames> > 3600 )
                break
            endif
        repeat
        RemoveParameter frames
    endif
    coop_orig_PlayIGCScene <...>
endscript

// A skipped shot of a story scene is skipped for both.
script coop_orig_igc_element_skip
endscript
script igc_element_skip
    if CoopInSession
        igc_anchor : GetSingleTag scene_name
        CoopSendSpawn call = coop_remote_skip params = { scene_name = <scene_name> }
    endif
    coop_orig_igc_element_skip <...>
endscript
script coop_remote_skip
    if NOT IsTrue igc_playing
        return
    endif
    if NOT ScreenElementExists id = IGC_current_dialog
        return
    endif
    coop_orig_igc_element_skip
endscript

// The story moves on when a player talks to its people (a flag): for both.
script coop_orig_game_progress_got_trigger
endscript
script game_progress_got_trigger
    if GotParam flag
        CoopSendSpawn call = coop_remote_progress params = { flag = <flag> }
    endif
    coop_orig_game_progress_got_trigger <...>
endscript
script coop_remote_progress
    if GetGlobalFlag flag = <flag>
        return
    endif
    CoopLog 'story: the friend moved it on'
    coop_wait_for_scene
    coop_orig_game_progress_got_trigger flag = <flag>
endscript

script coop_orig_CreateLostConnectionDialog
endscript
script CreateLostConnectionDialog
    if CoopWasActive
        CoopLog 'lost connection'
        return
    endif
    coop_orig_CreateLostConnectionDialog <...>
endscript

script coop_lobby_friend_here
    coop_message text = 'Co-op: your friend is here, start your story'
endscript

// A new story: the friend goes through the skater selection too, in their own game, then joins.
script coop_client_new_story
    killspawnedscript name = coop_join_start
    killspawnedscript name = attract_mode_timer
    CoopLog 'client: choosing a skater'
    change_gamemode_career
    load_pro_skater_set_custom
    GetPlayerAppearance player = 0
    CoopKeepLook look = <profile> own = 1
    SetGlobalFlag flag = CAREER_ONETIMEINTRO
    skater : remove_skater_from_world
    StopKeyboardHandler
    Zone_LoadLastPlayed
endscript

script coop_client_skater_chosen
    GetPlayerAppearance player = 0
    CoopKeepLook look = <profile>
    CoopLog 'client: skater chosen'
    coop_join_wait
endscript

script coop_orig_story_options_change_level
endscript
script story_options_change_level
    if CoopInLobby
        if NOT GotParam continue_story
            // reTHAWed's THUG2 story has no skater selection: the friend joins as they are.
            choose = 1
            if ScriptExists rtsm_is_thug2
                if rtsm_is_thug2
                    choose = 0
                endif
            endif
            if ( <choose> = 1 )
                CoopNewStory
            endif
            RemoveParameter choose
        endif
    endif
    coop_orig_story_options_change_level <...>
endscript

script coop_orig_Zone_LoadLastPlayed
endscript
script Zone_LoadLastPlayed
    if CoopChoosing
        if NOT GetGlobalFlag flag = CAREER_ONETIMEINTRO
            CoopSpawn call = coop_client_skater_chosen
            return
        endif
    endif
    coop_orig_Zone_LoadLastPlayed <...>
endscript

// Co-op opened in the menu: the story's first level starts as a co-op one.
script coop_orig_change_level
endscript
script change_level
    if CoopInLobby
        if GameModeEquals is_career
            if NOT ChecksumEquals a = <level> b = load_z_mainmenu
                if NOT ChecksumEquals a = <level> b = load_z_storyselect
                    CoopSpawn call = coop_host_open_level params = { level = <level> }
                    return
                endif
            endif
        endif
    endif
    if CoopInSession
        if CoopIsHost
            if NOT ChecksumEquals a = <level> b = load_z_mainmenu
                scene = 0
                if IsTrue igc_playing
                    scene = 1
                endif
                change coop_changing = 1
                coop_host_prepare_friend
                // A scene that began while waiting (a goal that ran out of time): its scripts must not outlive the level.
                if ( <scene> = 0 )
                    coop_skip_scene
                endif
                change coop_changing = 0
            endif
        endif
    endif
    coop_orig_change_level <...>
endscript

// Both take the old level down before the engine's level change: it is too late for the friend once the engine's
// message is there (their textures are gone, the panel still draws them).
coop_friend_ready = 0
coop_changing = 0

script coop_skip_scene
    tries = 0
    begin
        if NOT IsTrue igc_playing
            break
        endif
        if ( <tries> > 80 )
            break
        endif
        coop_orig_igc_element_skip
        tries = ( <tries> + 1 )
        wait 10 gameframes
    repeat
    if ( <tries> > 0 )
        wait 30 gameframes
    endif
endscript

script coop_host_prepare_friend
    change coop_friend_ready = 0
    CoopLog 'host: the friend takes the old level down first'
    CoopSendSpawn call = coop_client_prepare_level
    frames = 0
    begin
        if ( coop_friend_ready = 1 )
            break
        endif
        if NOT CoopInSession
            break
        endif
        if ( coop_friend_busy = 1 )
            change coop_friend_busy = 0
            frames = 0
        endif
        if ( <frames> > 1200 )
            CoopLog 'host: no answer from the friend'
            break
        endif
        frames = ( <frames> + 1 )
        wait 1 gameframe
    repeat
endscript

coop_friend_busy = 0
script coop_host_friend_busy
    change coop_friend_busy = 1
endscript
script coop_host_friend_ready
    change coop_friend_ready = 1
endscript

script coop_client_prepare_level
    // A scene running here (it can be this player's own) would lose its people in the middle.
    begin
        if ( cutscene_is_playing = 0 )
            break
        endif
        CoopSendSpawn call = coop_host_friend_busy
        wait 60 gameframes
    repeat
    coop_skip_scene
    CoopLog 'client: taking the old level down'
    exit_pause_menu
    dialog_box_exit
    DisplayLoadingScreen freeze
    FinishPendingZoneLoads
    cleanup_before_changing_level
    CoopSendSpawn call = coop_host_friend_ready
endscript

// The host's game refused the join: no menu is left to show the game's dialog in, so back to the main menu.
script coop_orig_CreateJoinRefusedDialog
endscript
script CreateJoinRefusedDialog
    if CoopIsActive
        CoopJoinRefused reason = <reason>
        CoopSpawn call = coop_client_refused
        return
    endif
    coop_orig_CreateJoinRefusedDialog <...>
endscript
script coop_client_refused
    CancelJoinServer
    restart_local_server
    begin
        if JoinServerComplete
            break
        else
            wait 1
        endif
    repeat
    changelevel level = load_z_mainmenu
    wait 120 gameframes
    coop_message text = 'Co-op: the host did not let you in, try again'
endscript

script coop_orig_cancel_join_server
endscript
script cancel_join_server
    if CoopIsActive // no answer to the join
        CoopJoinRefused reason = timeout
        CoopSpawn call = coop_client_refused
        return
    endif
    coop_orig_cancel_join_server <...>
endscript

// The game keeps either the skateboard's or the BMX's animations in memory (for the consoles' sake). In co-op the two
// players may need different ones: without them the friend stands with the arms out. On a PC both fit.
coop_both_anims = 0
script coop_orig_do_load_unloadable
endscript
script do_load_unloadable
    if ( have_loaded_unloadable = 1 )
        return
    endif
    coop_orig_do_load_unloadable
    if NOT CoopIsActive
        return
    endif
    SetDefaultPermanent 0
    if ( load_bike = 1 )
        LoadPak 'pak/unloadable_anims/unloadable_anims.pak' heap = UnloadableAnim
    else
        LoadPak 'pak/bmx_anims/bmx_anims.pak' heap = UnloadableAnim
    endif
    change coop_both_anims = 1
    CoopLog 'anims: skateboard and BMX loaded'
endscript
script coop_orig_do_unload_unloadable
endscript
script do_unload_unloadable
    if ( have_loaded_unloadable = 1 )
        if ( coop_both_anims = 1 )
            change coop_both_anims = 0
            if ( load_bike = 1 )
                BeginUnloadPak 'pak/unloadable_anims/unloadable_anims.pak'
                EndUnloadPak 'pak/unloadable_anims/unloadable_anims.pak'
            else
                BeginUnloadPak 'pak/bmx_anims/bmx_anims.pak'
                EndUnloadPak 'pak/bmx_anims/bmx_anims.pak'
            endif
        endif
    endif
    coop_orig_do_unload_unloadable
endscript
script coop_orig_swap_paks_for_bike
endscript
script swap_paks_for_bike
    if ( coop_both_anims = 1 )
        wait 2 gameframes
        BroadcastEvent Type = swap_paks_with_transition_finished
        BroadcastEvent Type = swap_paks_for_bike_finished
        return
    endif
    coop_orig_swap_paks_for_bike <...>
endscript

// The friend's BMX: an object of its own under the friend's skater. It plays what the friend's game plays on the bike.
coop_last_bike_anim = None
script coop_send_bike_anim
    if NOT GotParam anim
        return
    endif
    if GotParam Target // steering, wheels: parts the simple tree doesn't have
        return
    endif
    if GotParam Tree
        return
    endif
    if GotParam NoRestart // asked for every frame
        if ( <anim> = coop_last_bike_anim )
            return
        endif
    endif
    change coop_last_bike_anim = <anim>
    CoopSendSpawn call = coop_peer_bike_anim params = { <...> }
endscript
script coop_orig_Skater_PlayAnim
endscript
script Skater_PlayAnim
    if NOT GotParam not_a_skater
        if CoopSendsBike
            coop_send_bike_anim <...>
        endif
    endif
    coop_orig_Skater_PlayAnim <...>
endscript

script coop_peer_bike
    MangleChecksums a = coop_friend_bike b = <friend_id>
    if ( <on> = 1 )
        if NOT iscreated <mangled_id>
            <friend_id> : coop_make_friend_bike bike = <mangled_id>
        endif
        <friend_id> : SwitchOffAtomic board
    else
        CoopLog 'bike: the friend got off'
        CoopFriendBike
        if iscreated <mangled_id>
            <friend_id> : DestroyAllSpecialItems
        endif
        <friend_id> : SwitchOnAtomic board
    endif
endscript

script coop_make_friend_bike
    CoopLog 'bike: the friend is on a BMX'
    details = ( bike_details )
    AddParam Name = Name structure_name = details value = coop_friend_bike
    CreateSpecialItem {
        index = 0
        ( <details> )
        Tree = CatSkater_StaticAnimTree
        AnimEventTableName = SkaterAnimEventTable
        DefaultCommandTarget = Body
        DefaultWaitTarget = BodyTimer
        checksum = bike_details
    }
    if NOT iscreated <bike>
        CoopLog 'bike: could not be made'
        DestroyAllSpecialItems
        return
    endif
    // The simple tree: the skater's own has nodes that read the physics of a local skater.
    <bike> : Anim_UnInitTree
    <bike> : Anim_InitTree Tree = CatSkater_StaticAnimTree NodeIdDeclaration = [ Body BodyTimer BodyFlip BodyReverse BodySource ]
    CoopFriendBike id = <bike>
    if ( coop_both_anims = 1 )
        <bike> : NonSkater_PlayAnim anim = bmx_idle cycle blendperiod = 0
    endif
endscript

script coop_peer_bike_anim
    if NOT ( coop_both_anims = 1 )
        return
    endif
    MangleChecksums a = coop_friend_bike b = <friend_id>
    RemoveParameter friend_id
    if iscreated <mangled_id>
        <mangled_id> : NonSkater_PlayAnim <...>
    endif
endscript
