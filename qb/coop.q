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
    FlushDeadObjects
    InitSkaterHeaps
    InitNetMiscHeap
    SetNetworkMode LAN_MODE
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
        coop_message text = 'Co-op: load your story first, then host'
        return
    endif
    if NOT GameModeEquals is_career
        coop_message text = 'Co-op works in Story mode'
        return
    endif
    coop_wait_for_scene
    GetCurrentLevel
    coop_level = <level>
    CoopLog 'host: start'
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
    killspawnedscript name = attract_mode_timer
    wait 10 gameframes
    CoopSetRole 2
    if NOT CoopConnect
        CoopSetRole 0
        coop_message text = 'Co-op: no answer from the host (host_address in coop.ini)'
        return
    endif
    coop_message text = 'Co-op: connected, waiting for the host'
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
endscript

script coop_goal_done_wait
    coop_message text = 'Done! Waiting for the other player'
endscript

script coop_peer_goal_done
    coop_message text = 'The other player has done this goal - your turn'
endscript

script coop_wrong_game
    coop_message text = 'Co-op: only one of you has reTHAWed'
endscript
