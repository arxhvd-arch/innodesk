<?php

use Illuminate\Support\Facades\Schedule;

Schedule::command('innodesk:close-stale-sessions')->everyFiveMinutes()->withoutOverlapping();
