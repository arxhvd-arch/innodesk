<?php

use Carbon\CarbonInterface;

if (! function_exists('pkt')) {
    /** Format a UTC timestamp in Pakistan time for display. */
    function pkt(?CarbonInterface $dt, string $format = 'd M Y, h:i A'): string
    {
        return $dt ? $dt->copy()->timezone('Asia/Karachi')->format($format) : '–';
    }
}
