<?php

/**
 * @file plugins/themes/saffron/SaffronThemePlugin.php
 *
 * Plugin class for OJS 3.4 and newer.
 */

namespace APP\plugins\themes\saffron;

use PKP\plugins\ThemePlugin;

require_once __DIR__ . '/SaffronThemeTrait.php';

class SaffronThemePlugin extends ThemePlugin
{
    use \SaffronThemeTrait;
}
