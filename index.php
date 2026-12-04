<?php

/**
 * @file plugins/themes/saffron/index.php
 *
 * Saffron theme for OJS 3.3, 3.4 and 3.5.
 * Loads the plugin class that matches the installed OJS version.
 */

$saffronRoot = defined('BASE_SYS_DIR') ? BASE_SYS_DIR : dirname(__DIR__, 3);

// OJS 3.4+ ships the namespaced PKP\plugins\Hook class; OJS 3.3 does not.
if (file_exists($saffronRoot . '/lib/pkp/classes/plugins/Hook.php')) {
    require_once __DIR__ . '/SaffronThemePlugin.php';
    return new \APP\plugins\themes\saffron\SaffronThemePlugin();
}

require_once __DIR__ . '/legacy/SaffronThemePlugin.php';
return new SaffronThemePlugin();
