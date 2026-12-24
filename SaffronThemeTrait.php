<?php

/**
 * @file plugins/themes/saffron/SaffronThemeTrait.php
 *
 * Shared logic of the Saffron theme. Works on OJS 3.3, 3.4 and 3.5: the
 * version-specific plugin classes only differ in the base class they extend.
 *
 * Saffron is a child theme of the OJS default theme. It replaces the header,
 * footer and journal homepage, and restyles everything else with its own CSS.
 */

trait SaffronThemeTrait
{
    /** Default values of the theme options. */
    protected $saffronDefaults = [
        'primaryColor' => '#2C3E62',
        'accentColor' => '#0B6FAE',
        'footerColor' => '#22304A',
    ];

    /** Homepage sections that can be switched on and off. */
    protected $saffronSections = ['features', 'about', 'cfp', 'tiles', 'procedure', 'announcements', 'issue', 'blocks'];

    /** Public pages that show the list of latest articles in the side rail. */
    protected $saffronRailPages = ['', 'index', 'issue', 'article', 'about', 'announcement', 'search', 'catalog'];

    /**
     * @copydoc ThemePlugin::init()
     */
    public function init()
    {
        $this->setParent('defaultthemeplugin');

        $this->addSaffronOptions();

        // Options of the parent theme that Saffron replaces with its own.
        if (method_exists($this, 'removeOption')) {
            foreach (['baseColour', 'useHomepageImageAsHeader', 'showDescriptionInJournalIndex'] as $parentOption) {
                $this->removeOption($parentOption);
            }
        }

        $primary = $this->saffronColor('primaryColor');
        $accent = $this->saffronColor('accentColor');
        $footer = $this->saffronColor('footerColor');

        // Recolour the parent theme's own components (forms, buttons, links).
        $this->modifyStyle('stylesheet', ['addLessVariables' => join('', [
            '@bg-base:' . $primary . ';',
            '@text-bg-base:#fff;',
            '@primary:' . $accent . ';',
            '@primary-lift:' . $this->saffronShade($accent, -0.25) . ';',
        ])]);

        // Fonts and icons
        $this->addStyle(
            'saffronFonts',
            'https://fonts.googleapis.com/css2?family=Merriweather:ital,wght@0,400;0,700;1,400;1,700&family=Source+Sans+3:ital,wght@0,400;0,600;0,700;1,400&display=swap',
            ['baseUrl' => '']
        );
        $this->addStyle(
            'saffronIcons',
            'https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css',
            ['baseUrl' => '']
        );

        // Theme stylesheet, loaded after the parent theme's stylesheet.
        $this->addStyle('saffron', 'styles/saffron.css', ['priority' => 15]);
        $this->addStyle(
            'saffronVariables',
            ':root{'
                . '--sf-primary:' . $primary . ';'
                . '--sf-primary-rgb:' . $this->saffronRgb($primary) . ';'
                . '--sf-accent:' . $accent . ';'
                . '--sf-primary-dark:' . $this->saffronShade($primary, -0.25) . ';'
                . '--sf-link:' . $accent . ';'
                . '--sf-link-dark:' . $this->saffronShade($accent, -0.25) . ';'
                . '--sf-dark:' . $footer . ';'
                . '--sf-sub:' . $this->saffronShade($accent, 0.45) . ';'
                . '}',
            ['inline' => true, 'priority' => 15]
        );

        $this->addScript('saffron', 'js/saffron.js');

        $this->saffronAddHook('TemplateManager::display', [$this, 'saffronLoadTemplateData']);
    }

    /**
     * Register the options shown under Website > Appearance > Theme.
     */
    protected function addSaffronOptions()
    {
        $t = function ($key) {
            return __('plugins.themes.saffron.option.' . $key);
        };

        $this->addOption('primaryColor', 'FieldColor', [
            'label' => $t('primaryColor'),
            'description' => $t('primaryColor.description'),
            'default' => $this->saffronDefaults['primaryColor'],
        ]);
        $this->addOption('accentColor', 'FieldColor', [
            'label' => $t('accentColor'),
            'description' => $t('accentColor.description'),
            'default' => $this->saffronDefaults['accentColor'],
        ]);
        $this->addOption('footerColor', 'FieldColor', [
            'label' => $t('footerColor'),
            'default' => $this->saffronDefaults['footerColor'],
        ]);

        $this->addOption('mastheadStyle', 'FieldSelect', [
            'label' => $t('mastheadStyle'),
            'description' => $t('mastheadStyle.description'),
            'options' => [
                ['value' => 'auto', 'label' => $t('mastheadStyle.auto')],
                ['value' => 'color', 'label' => $t('mastheadStyle.color')],
                ['value' => 'light', 'label' => $t('mastheadStyle.light')],
            ],
            'default' => 'auto',
        ]);

        $this->addOption('latestArticles', 'FieldOptions', [
            'type' => 'radio',
            'label' => $t('latestArticles'),
            'description' => $t('latestArticles.description'),
            'options' => [
                ['value' => 'show', 'label' => $t('latestArticles.show')],
                ['value' => 'hide', 'label' => $t('latestArticles.hide')],
            ],
            'default' => 'show',
        ]);

        $textOptions = ['topbarText', 'heroTagline', 'heroInfo', 'cfpTitle'];
        foreach ($textOptions as $name) {
            $this->addOption($name, 'FieldText', [
                'label' => $t($name),
                'description' => $t($name . '.description'),
                'default' => '',
            ]);
        }

        $this->addOption('cfpText', 'FieldTextarea', [
            'label' => $t('cfpText'),
            'description' => $t('cfpText.description'),
            'default' => '',
        ]);
        $this->addOption('cfpUrl', 'FieldText', [
            'label' => $t('cfpUrl'),
            'description' => $t('cfpUrl.description'),
            'default' => '',
        ]);
        $this->addOption('journalInfo', 'FieldTextarea', [
            'label' => $t('journalInfo'),
            'description' => $t('journalInfo.description'),
            'default' => '',
        ]);
        $this->addOption('indexingLogos', 'FieldTextarea', [
            'label' => $t('indexingLogos'),
            'description' => $t('indexingLogos.description'),
            'default' => '',
        ]);
        $this->addOption('sintaUrl', 'FieldText', [
            'label' => $t('sintaUrl'),
            'description' => $t('sintaUrl.description'),
            'default' => '',
        ]);
        $sintaGrades = [['value' => '', 'label' => $t('sintaGrade.none')]];
        foreach (['S1', 'S2', 'S3', 'S4', 'S5', 'S6'] as $grade) {
            $sintaGrades[] = ['value' => $grade, 'label' => $grade];
        }
        $this->addOption('sintaGrade', 'FieldSelect', [
            'label' => $t('sintaGrade'),
            'description' => $t('sintaGrade.description'),
            'options' => $sintaGrades,
            'default' => '',
        ]);
        $this->addOption('sintaCertificateUrl', 'FieldText', [
            'label' => $t('sintaCertificateUrl'),
            'description' => $t('sintaCertificateUrl.description'),
            'default' => '',
        ]);
        $this->addOption('sintaLogoUrl', 'FieldText', [
            'label' => $t('sintaLogoUrl'),
            'description' => $t('sintaLogoUrl.description'),
            'default' => '',
        ]);
        $this->addOption('sintaDecree', 'FieldText', [
            'label' => $t('sintaDecree'),
            'description' => $t('sintaDecree.description'),
            'default' => '',
        ]);

        $this->addOption('whatsappNumber', 'FieldText', [
            'label' => $t('whatsappNumber'),
            'description' => $t('whatsappNumber.description'),
            'default' => '',
        ]);

        foreach (['Facebook', 'Instagram', 'X', 'Linkedin', 'Youtube'] as $network) {
            $this->addOption('social' . $network, 'FieldText', [
                'label' => $t('social' . $network),
                'default' => '',
            ]);
        }

        $sectionOptions = [];
        foreach ($this->saffronSections as $section) {
            $sectionOptions[] = ['value' => $section, 'label' => $t('section.' . $section)];
        }
        $this->addOption('homeSections', 'FieldOptions', [
            'type' => 'checkbox',
            'label' => $t('homeSections'),
            'description' => $t('homeSections.description'),
            'options' => $sectionOptions,
            'default' => $this->saffronSections,
        ]);
    }

    /**
     * Prepare the data the Saffron templates use, as the template variable $saffron.
     *
     * @param string $hookName
     * @param array $args [TemplateManager, string template]
     *
     * @return bool
     */
    public function saffronLoadTemplateData($hookName, $args)
    {
        $templateMgr = $args[0];
        $context = $templateMgr->getTemplateVars('currentContext');
        $requestedPage = (string) $templateMgr->getTemplateVars('requestedPage');

        $sections = $this->getOption('homeSections');
        if (is_string($sections)) {
            $decoded = json_decode($sections, true);
            $sections = is_array($decoded) ? $decoded : explode(',', $sections);
        }
        if (!is_array($sections)) {
            $sections = $this->saffronSections;
        }
        $show = [];
        foreach ($this->saffronSections as $section) {
            $show[$section] = in_array($section, $sections);
        }

        $issns = [];
        if ($context) {
            if ($context->getData('onlineIssn')) {
                $issns[] = 'e-ISSN ' . $context->getData('onlineIssn');
            }
            if ($context->getData('printIssn')) {
                $issns[] = 'p-ISSN ' . $context->getData('printIssn');
            }
        }

        $heroInfo = trim((string) $this->getOption('heroInfo'));
        if ($heroInfo === '') {
            $heroInfo = join(' | ', $issns);
        }

        $social = [];
        $icons = ['Facebook' => 'facebook', 'Instagram' => 'instagram', 'X' => 'twitter-x', 'Linkedin' => 'linkedin', 'Youtube' => 'youtube'];
        foreach ($icons as $network => $icon) {
            $url = $this->saffronUrl($this->getOption('social' . $network));
            if ($url) {
                $social[] = ['url' => $url, 'icon' => $icon, 'name' => $network];
            }
        }

        $announcements = $templateMgr->getTemplateVars('announcements');
        if ($announcements instanceof \Traversable) {
            $announcements = iterator_to_array($announcements, false);
        }
        $numAnnouncements = (int) $templateMgr->getTemplateVars('numAnnouncementsHomepage');
        $announcements = is_array($announcements) && $numAnnouncements
            ? array_slice(array_values($announcements), 0, $numAnnouncements)
            : [];

        $latest = $context
            && in_array($requestedPage, $this->saffronRailPages)
            && $this->getOption('latestArticles') !== 'hide'
            ? $this->saffronLatestArticles($context)
            : [];

        $isHome = $context && ($requestedPage === '' || $requestedPage === 'index');
        $issue = $isHome ? $templateMgr->getTemplateVars('issue') : null;
        $journalInfo = $this->saffronJournalInfo($context);
        $description = $isHome ? (string) $context->getLocalizedData('description') : '';
        if ($description !== '' && trim((string) $this->getOption('journalInfo')) === '') {
            [$rows, $rest] = $this->saffronSplitDescription($description);
            if ($rows) {
                $journalInfo = $rows;
                $description = $rest;
            }
        }

        $templateMgr->assign('saffron', [
            'description' => $description,
            'hasIssueCover' => $this->saffronHasCover($issue),
            'hasIssueArticles' => $this->saffronHasArticles($templateMgr->getTemplateVars('publishedSubmissions')),
            'isOjs33' => !class_exists('PKP\plugins\Hook'),
            'latest' => $latest,
            'isHome' => $isHome,
            'show' => $show,
            'topbarText' => trim((string) $this->getOption('topbarText')),
            'heroTagline' => trim((string) $this->getOption('heroTagline')),
            'heroInfo' => $heroInfo,
            'heroInfoParts' => array_filter(array_map('trim', explode('|', $heroInfo)), 'strlen'),
            'masthead' => (string) $this->getOption('mastheadStyle'),
            'teamOp' => $this->saffronTeamOp(),
            'issnText' => join(' | ', $issns),
            'cfpTitle' => trim((string) $this->getOption('cfpTitle')),
            'cfpText' => trim((string) $this->getOption('cfpText')),
            'cfpUrl' => $this->saffronUrl($this->getOption('cfpUrl')),
            'journalInfo' => $journalInfo,
            'logos' => $this->saffronLogos(),
            'sinta' => $this->saffronSinta(),
            'whatsapp' => preg_replace('/\D+/', '', (string) $this->getOption('whatsappNumber')),
            'social' => $social,
            'announcements' => $announcements,
            'year' => date('Y'),
        ]);

        return false;
    }

    /**
     * Many journals open their description with a two-column table of facts.
     * Returns its rows for the list beside the cover, and the description
     * without that table, so that the facts are not shown twice.
     *
     * @return array [rows, remaining HTML]; no rows when there is no such table
     */
    protected function saffronSplitDescription($html)
    {
        $none = [[], $html];
        if (stripos($html, '<table') === false || !class_exists('DOMDocument')) {
            return $none;
        }
        $doc = new \DOMDocument();
        $previous = libxml_use_internal_errors(true);
        $loaded = $doc->loadHTML('<?xml encoding="utf-8"?><div>' . $html . '</div>');
        libxml_clear_errors();
        libxml_use_internal_errors($previous);
        $root = $loaded ? $doc->getElementsByTagName('div')->item(0) : null;
        $table = $root ? $root->getElementsByTagName('table')->item(0) : null;
        if (!$table) {
            return $none;
        }

        $rows = [];
        foreach ($table->getElementsByTagName('tr') as $tr) {
            $cells = [];
            foreach ($tr->childNodes as $cell) {
                if (!in_array($cell->nodeName, ['td', 'th'])) {
                    continue;
                }
                $text = trim(preg_replace('/[\s\x{00A0}]+/u', ' ', $cell->textContent));
                // Some tables keep the colon in a column of its own
                if ($text !== '' && $text !== ':') {
                    $cells[] = [$text, $cell];
                }
            }
            if (!$cells) {
                continue;
            }
            if (count($cells) !== 2) {
                return $none;
            }
            $value = '';
            foreach ($cells[1][1]->childNodes as $node) {
                $value .= $doc->saveHTML($node);
            }
            $value = preg_replace('/^(?:\s|&nbsp;|\x{00A0})*:/u', '', strip_tags($value, '<a><em><i><strong><b><br><sup><sub>'));
            $rows[] = [
                'label' => rtrim($cells[0][0], ': '),
                'value' => ltrim($cells[1][0], ': '),
                'html' => trim($value),
            ];
        }
        if (count($rows) < 3) {
            return $none;
        }

        $table->parentNode->removeChild($table);
        $rest = '';
        foreach ($root->childNodes as $node) {
            $rest .= $doc->saveHTML($node);
        }
        return [$rows, trim(strip_tags($rest, '<img><iframe>')) === '' ? '' : $rest];
    }

    /** Whether the cover image of an issue is set and its file still exists. */
    protected function saffronHasCover($issue)
    {
        if (!$issue || !$issue->getLocalizedCoverImage()) {
            return false;
        }
        if (class_exists('APP\file\PublicFileManager')) {
            $manager = new \APP\file\PublicFileManager();
        } else {
            import('classes.file.PublicFileManager');
            $manager = new \PublicFileManager();
        }
        return is_file($manager->getContextFilesPath($issue->getJournalId()) . '/' . $issue->getLocalizedCoverImage());
    }

    /** Whether any section of the current issue has an article. */
    protected function saffronHasArticles($sections)
    {
        foreach ((array) $sections as $section) {
            if (!empty($section['articles'])) {
                return true;
            }
        }
        return false;
    }

    /**
     * The "journal information" list: from the theme option when it is filled
     * in (one "Label: Value" per line), otherwise from the journal settings.
     */
    protected function saffronJournalInfo($context)
    {
        $rows = [];
        foreach (preg_split('/\R/', (string) $this->getOption('journalInfo')) as $line) {
            $line = trim($line);
            if ($line === '') {
                continue;
            }
            $parts = explode(':', $line, 2);
            $rows[] = count($parts) === 2
                ? ['label' => trim($parts[0]), 'value' => trim($parts[1])]
                : ['label' => '', 'value' => $line];
        }
        if ($rows || !$context) {
            return $rows;
        }

        $auto = [
            'title' => $context->getLocalizedName(),
            'abbreviation' => $context->getLocalizedData('abbreviation') ?: $context->getLocalizedData('acronym'),
            'onlineIssn' => $context->getData('onlineIssn'),
            'printIssn' => $context->getData('printIssn'),
            'publisher' => $context->getData('publisherInstitution'),
            'email' => $context->getData('contactEmail'),
        ];
        foreach ($auto as $key => $value) {
            if ($value) {
                $rows[] = ['label' => __('plugins.themes.saffron.info.' . $key), 'value' => $value];
            }
        }
        return $rows;
    }

    /**
     * SINTA accreditation menu: shown when a SINTA profile or certificate link is set.
     */
    protected function saffronSinta()
    {
        $grade = strtoupper(trim((string) $this->getOption('sintaGrade')));
        $sinta = [
            'url' => $this->saffronUrl($this->getOption('sintaUrl')),
            'grade' => preg_match('/^S[1-6]$/', $grade) ? $grade : '',
            'certificateUrl' => $this->saffronUrl($this->getOption('sintaCertificateUrl')),
            'logo' => $this->saffronUrl($this->getOption('sintaLogoUrl')),
            'decree' => trim((string) $this->getOption('sintaDecree')),
        ];
        return ($sinta['url'] || $sinta['certificateUrl']) ? $sinta : null;
    }

    /**
     * Indexing logos: one "image URL | link URL | name" per line.
     */
    protected function saffronLogos()
    {
        $logos = [];
        foreach (preg_split('/\R/', (string) $this->getOption('indexingLogos')) as $line) {
            $parts = array_map('trim', explode('|', $line));
            $image = $this->saffronUrl($parts[0] ?? '');
            if (!$image) {
                continue;
            }
            $logos[] = [
                'image' => $image,
                'url' => $this->saffronUrl($parts[1] ?? ''),
                'name' => $parts[2] ?? '',
            ];
        }
        return $logos;
    }

    /**
     * Register a hook on OJS 3.3 (HookRegistry) or 3.4+ (Hook).
     */
    protected function saffronAddHook($hookName, $callback)
    {
        if (class_exists('PKP\plugins\Hook')) {
            \PKP\plugins\Hook::add($hookName, $callback);
        } else {
            \HookRegistry::register($hookName, $callback);
        }
    }

    /**
     * The five most recently published articles, as [path, title] rows.
     */
    protected function saffronLatestArticles($context)
    {
        $published = 3; // STATUS_PUBLISHED
        if (class_exists('APP\facades\Repo')) {
            $submissions = \APP\facades\Repo::submission()
                ->getCollector()
                ->filterByContextIds([$context->getId()])
                ->filterByStatus([$published])
                ->orderBy('datePublished', 'DESC')
                ->limit(5)
                ->getMany();
        } else {
            $submissions = \Services::get('submission')->getMany([
                'contextId' => $context->getId(),
                'status' => $published,
                'orderBy' => 'datePublished',
                'orderDirection' => 'DESC',
                'count' => 5,
            ]);
        }
        $rows = [];
        foreach ($submissions as $submission) {
            $publication = $submission->getCurrentPublication();
            if ($publication) {
                $rows[] = [
                    'path' => $submission->getBestId(),
                    'title' => $publication->getLocalizedTitle(null, 'html'),
                ];
            }
        }
        return $rows;
    }

    /** The editorial team page moved to about/editorialMasthead in OJS 3.5. */
    protected function saffronTeamOp()
    {
        return method_exists('PKP\pages\about\AboutContextHandler', 'editorialMasthead')
            ? 'editorialMasthead'
            : 'editorialTeam';
    }

    /** Accept only http(s) and site-relative URLs. */
    protected function saffronUrl($url)
    {
        $url = trim((string) $url);
        if ($url === '') {
            return '';
        }
        return preg_match('#^(https?://|/)#i', $url) ? $url : '';
    }

    /** A colour option, falling back to the default when it is not a #rrggbb value. */
    protected function saffronColor($name)
    {
        $value = (string) $this->getOption($name);
        return preg_match('/^#[0-9a-f]{6}$/i', $value) ? strtoupper($value) : $this->saffronDefaults[$name];
    }

    /** "r, g, b" of a #rrggbb colour. */
    protected function saffronRgb($hex)
    {
        return join(', ', array_map('hexdec', str_split(ltrim($hex, '#'), 2)));
    }

    /** Lighten (positive) or darken (negative) a #rrggbb colour by a fraction. */
    protected function saffronShade($hex, $amount)
    {
        $out = '#';
        foreach (str_split(ltrim($hex, '#'), 2) as $channel) {
            $value = hexdec($channel);
            $value = $amount < 0 ? $value * (1 + $amount) : $value + (255 - $value) * $amount;
            $out .= str_pad(dechex((int) round(max(0, min(255, $value)))), 2, '0', STR_PAD_LEFT);
        }
        return strtoupper($out);
    }

    /**
     * @copydoc Plugin::getDisplayName()
     */
    public function getDisplayName()
    {
        return __('plugins.themes.saffron.name');
    }

    /**
     * @copydoc Plugin::getDescription()
     */
    public function getDescription()
    {
        return __('plugins.themes.saffron.description');
    }
}
