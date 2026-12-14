if exists('g:loaded_auto_light_dark')
    finish " load only once
endif

let g:loaded_auto_light_dark = 1

let s:save_cpo = &cpo
set cpo&vim

if !exists("g:auto_light_dark_update_ms")
    let g:auto_light_dark_update_ms = 10000 " 10 seconds
endif

let s:dark_mode = "dark"
let s:light_mode = "light"

let g:interface_mode = "unknown"

function CallUserDarkMode()
    let g:interface_mode = s:dark_mode
    call call(function("DarkMode"), [])
endfunction

function CallUserLightMode()
    let g:interface_mode = s:light_mode
    call call(function("LightMode"), [])
endfunction

function AfterModeChanged()
    if exists('g:loaded_lightline')
        call lightline#init()
        call lightline#colorscheme()
    endif
endfunction

let s:has_defaults = executable('defaults')
let s:defaults_cmd = ['defaults', 'read', '-g', 'AppleInterfaceStyle']
let s:startup_timeout_s = 0.5

function ApplyDesiredMode(desired_interface_mode)
    if g:interface_mode ==? a:desired_interface_mode
        " avoid unneeded changes to prevent screen flash
        return
    endif

    if a:desired_interface_mode ==? s:dark_mode
        call CallUserDarkMode()
    else
        call CallUserLightMode()
    endif

    call AfterModeChanged()
endfunction

function OnDefaultsExit(job, exit_status)
    let l:desired = a:exit_status ==? 0 ? s:dark_mode : s:light_mode
    call ApplyDesiredMode(l:desired)
endfunction

function FallbackDesiredMode()
    if (strftime('%H')) > 17 " is it past 5PM (night time)?
        return s:dark_mode
    endif

    return s:light_mode
endfunction

function SetLightDarkMode(...)
    if s:has_defaults && has('job')
        call job_start(s:defaults_cmd, {'exit_cb': 'OnDefaultsExit'})
        return
    endif

    call ApplyDesiredMode(FallbackDesiredMode())
endfunction

" blocks so the first screen is drawn in the right mode instead of flashing
function SetLightDarkModeSync()
    if !(s:has_defaults && has('job'))
        call SetLightDarkMode()
        return
    endif

    let l:job = job_start(s:defaults_cmd, {'out_io': 'null', 'err_io': 'null'})
    let l:start = reltime()
    while job_status(l:job) ==# 'run'
        if reltimefloat(reltime(l:start)) > s:startup_timeout_s
            call job_stop(l:job, 'kill')
            echomsg 'auto-light-dark: defaults timed out, using fallback mode'
            call ApplyDesiredMode(FallbackDesiredMode())
            return
        endif
        sleep 1m
    endwhile

    if job_status(l:job) !=# 'dead'
        echomsg 'auto-light-dark: could not run defaults, using fallback mode'
        call ApplyDesiredMode(FallbackDesiredMode())
        return
    endif

    call OnDefaultsExit(l:job, job_info(l:job).exitval)
endfunction

call SetLightDarkModeSync()
call timer_start(g:auto_light_dark_update_ms, "SetLightDarkMode", {"repeat": -1})

let &cpo = s:save_cpo
unlet s:save_cpo
