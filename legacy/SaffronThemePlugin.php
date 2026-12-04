<?php

/**
 * @file plugins/themes/saffron/legacy/SaffronThemePlugin.php
 *
 * Plugin class for OJS 3.3.
 */

import('lib.pkp.classes.plugins.ThemePlugin');

require_once dirname(__DIR__) . '/SaffronThemeTrait.php';

class SaffronThemePlugin extends ThemePlugin
{
    use SaffronThemeTrait;
}
