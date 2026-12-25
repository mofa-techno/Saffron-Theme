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

    /** @var array|null Published issues, newest first; see saffronIssuesByAge() */
    protected $saffronIssues = null;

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
                ['value' => 'issue', 'label' => $t('latestArticles.issue')],
                ['value' => 'hide', 'label' => $t('latestArticles.hide')],
            ],
            'default' => 'show',
        ]);

        $this->addOption('articleOrder', 'FieldOptions', [
            'type' => 'radio',
            'label' => $t('articleOrder'),
            'description' => $t('articleOrder.description'),
            'options' => [
                ['value' => 'pages', 'label' => $t('articleOrder.pages')],
                ['value' => 'manual', 'label' => $t('articleOrder.manual')],
            ],
            'default' => 'pages',
        ]);

        foreach (['crossmark' => ['auto', 'show', 'hide'], 'dimensions' => ['show', 'cited', 'hide']] as $name => $values) {
            $choices = [];
            foreach ($values as $value) {
                $choices[] = ['value' => $value, 'label' => $t($name . '.' . $value)];
            }
            $this->addOption($name, 'FieldOptions', [
                'type' => 'radio',
                'label' => $t($name),
                'description' => $t($name . '.description'),
                'options' => $choices,
                'default' => $values[0],
            ]);
        }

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

        $isHome = $context && ($requestedPage === '' || $requestedPage === 'index');
        $issue = $isHome ? $templateMgr->getTemplateVars('issue') : null;
        $sectionsOfIssue = $templateMgr->getTemplateVars('publishedSubmissions');
        $hasIssueArticles = $this->saffronHasArticles($sectionsOfIssue);
        if ($hasIssueArticles) {
            $templateMgr->assign('publishedSubmissions', $this->saffronSortByPages($sectionsOfIssue));
        }

        $showLatest = $context
            && in_array($requestedPage, $this->saffronRailPages)
            && $this->getOption('latestArticles') !== 'hide';
        $needsFilledIssue = $isHome && $issue && !$hasIssueArticles && $show['issue'];
        $latest = [];
        if ($showLatest) {
            $latest = $this->saffronArticleRows($this->getOption('latestArticles') === 'issue'
                ? $this->saffronNewestByIssue($context, 5)
                : array_slice($this->saffronNewestSubmissions($context), 0, 5));
        }
        $mostRead = $latest ? $this->saffronArticleRows($this->saffronMostRead($context)) : [];
        $filledIssue = $needsFilledIssue ? $this->saffronFilledIssue($context) : null;

        $issues = $requestedPage === 'issue' ? $templateMgr->getTemplateVars('issues') : null;

        $journalInfo = $this->saffronJournalInfo($context);
        $description = $isHome ? (string) $context->getLocalizedData('description') : '';
        if ($description !== '' && trim((string) $this->getOption('journalInfo')) === '') {
            [$rows, $rest] = $this->saffronSplitDescription($description);
            if ($rows) {
                $journalInfo = $rows;
                $description = $rest;
            }
        }

        $badges = $requestedPage === 'article' ? $this->saffronBadges($templateMgr) : null;
        $related = [];
        if ($context && $requestedPage === 'article'
            && $templateMgr->getTemplateVars('article') && $templateMgr->getTemplateVars('publication')) {
            $related = $this->saffronRelatedArticles(
                $context,
                $templateMgr->getTemplateVars('article'),
                $templateMgr->getTemplateVars('publication')
            );
        }
        if ($context) {
            $this->saffronAddPreview($templateMgr, $this->getRequest(), $context, $requestedPage, $description);
        }

        $templateMgr->assign('saffron', [
            'related' => $related,
            'badges' => $badges,
            'hasAnnouncements' => $context && $context->getData('enableAnnouncements'),
            'description' => $description,
            'hasIssueCover' => $this->saffronHasCover($issue),
            'hasIssueArticles' => $hasIssueArticles,
            'filledIssue' => $filledIssue ? $filledIssue[0] : null,
            'filledIssueSections' => $filledIssue ? $filledIssue[1] : [],
            'archive' => is_array($issues) ? $this->saffronArchive($issues) : [],
            'brand' => $context ? $this->saffronBrand($context) : null,
            'mostRead' => $mostRead,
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
     * Published submissions of a journal, newest first.
     *
     * @return array
     */
    protected function saffronNewestSubmissions($context)
    {
        $published = 3; // STATUS_PUBLISHED
        $count = 20; // More than shown, because many can share one date
        if (class_exists('APP\facades\Repo')) {
            $found = \APP\facades\Repo::submission()
                ->getCollector()
                ->filterByContextIds([$context->getId()])
                ->filterByStatus([$published])
                ->orderBy('datePublished', 'DESC')
                ->limit($count)
                ->getMany();
        } else {
            $found = \Services::get('submission')->getMany([
                'contextId' => $context->getId(),
                'status' => $published,
                'orderBy' => 'datePublished',
                'orderDirection' => 'DESC',
                'count' => $count,
            ]);
        }
        $submissions = [];
        foreach ($found as $submission) {
            if ($submission->getCurrentPublication()) {
                $submissions[] = $submission;
            }
        }
        usort($submissions, function ($a, $b) {
            return [$b->getCurrentPublication()->getData('datePublished'), $b->getId()]
                <=> [$a->getCurrentPublication()->getData('datePublished'), $a->getId()];
        });
        return $submissions;
    }

    /** [path, title] rows for a list of article links. */
    protected function saffronArticleRows($submissions)
    {
        $rows = [];
        foreach ($submissions as $submission) {
            $rows[] = [
                'path' => $submission->getBestId(),
                'title' => $submission->getCurrentPublication()->getLocalizedTitle(null, 'html'),
            ];
        }
        return $rows;
    }

    /**
     * The five articles with the most page views in the past year.
     *
     * Adding up the statistics is slow on a large journal, so the result is
     * kept in the plugin settings and renewed once a day.
     */
    protected function saffronMostRead($context)
    {
        $contextId = $context->getId();
        $cache = json_decode((string) $this->getSetting($contextId, 'mostReadCache'), true);
        if (!is_array($cache) || !isset($cache['time'], $cache['ids']) || $cache['time'] < time() - 86400) {
            $cache = ['time' => time(), 'ids' => []];
            try {
                $cache['ids'] = $this->saffronMostReadIds($contextId);
                $this->updateSetting($contextId, 'mostReadCache', json_encode($cache), 'string');
            } catch (\Throwable $e) {
                error_log('Saffron theme: ' . $e->getMessage());
            }
        }

        return $this->saffronLoadSubmissions($context, $cache['ids'], 5);
    }

    /** Ids of the most viewed submissions; a few extra in case some are withdrawn. */
    protected function saffronMostReadIds($contextId)
    {
        $args = [
            'contextIds' => [$contextId],
            'dateStart' => date('Y-m-d', strtotime('-1 year')),
            'dateEnd' => date('Y-m-d', strtotime('yesterday')),
            'assocTypes' => [1048585], // ASSOC_TYPE_SUBMISSION
            'count' => 10,
        ];
        if (!class_exists('PKP\plugins\Hook')) {
            $rows = \Services::get('stats')->getOrderedObjects('submission_id', 'DESC', $args);
            return array_column($rows, 'id');
        }
        $service = class_exists('APP\core\Services')
            ? \APP\core\Services::get('publicationStats')
            : app()->get('publicationStats');
        $ids = [];
        foreach ($service->getTotals($args) as $row) {
            $ids[] = (int) $row->submission_id;
        }
        return array_slice($ids, 0, 10);
    }

    /**
     * All published issues, newest first.
     *
     * Issues are compared by year, volume and number. Publication dates are
     * no guide here: an article added late to an old issue has a recent date.
     *
     * @return array
     */
    protected function saffronIssuesByAge($context)
    {
        if ($this->saffronIssues !== null) {
            return $this->saffronIssues;
        }
        if (class_exists('APP\facades\Repo')) {
            $found = \APP\facades\Repo::issue()
                ->getCollector()
                ->filterByContextIds([$context->getId()])
                ->filterByPublished(true)
                ->getMany();
        } else {
            $found = \DAORegistry::getDAO('IssueDAO')->getPublishedIssues($context->getId())->toArray();
        }
        $issues = [];
        foreach ($found as $issue) {
            $issues[] = $issue;
        }
        $rank = function ($issue) {
            return [
                (int) ($issue->getYear() ?: substr((string) $issue->getDatePublished(), 0, 4)),
                (int) $issue->getVolume(),
                (int) $issue->getNumber(),
                (string) $issue->getDatePublished(),
            ];
        };
        usort($issues, function ($a, $b) use ($rank) {
            return $rank($b) <=> $rank($a);
        });
        return $this->saffronIssues = $issues;
    }

    /** The articles of an issue, by section, as OJS prints them. */
    protected function saffronIssueSections($context, $issue)
    {
        $issueId = (int) $issue->getId();
        $sections = class_exists('APP\facades\Repo')
            ? \APP\facades\Repo::submission()->getInSections($issueId, $context->getId())
            : \Services::get('submission')->getInSections($issueId, $context->getId());
        return $this->saffronSortByPages($sections);
    }

    /**
     * Order the articles of each section by their first page. Articles without
     * page numbers keep their order and come last.
     */
    protected function saffronSortByPages($sections)
    {
        if ($this->getOption('articleOrder') === 'manual') {
            return $sections;
        }
        foreach ($sections as $key => $section) {
            if (empty($section['articles'])) {
                continue;
            }
            $rows = [];
            foreach ($section['articles'] as $article) {
                $publication = $article->getCurrentPublication();
                $pages = $publication ? (string) $publication->getData('pages') : '';
                $rows[] = [$this->saffronFirstPage($pages), count($rows), $article];
            }
            usort($rows, function ($a, $b) {
                return [$a[0], $a[1]] <=> [$b[0], $b[1]];
            });
            $sections[$key]['articles'] = array_column($rows, 2);
        }
        return $sections;
    }

    /** First page as a sortable number: roman pages, then arabic ones, then none. */
    protected function saffronFirstPage($pages)
    {
        if (preg_match('/^\s*([ivxlc]+)\b/i', $pages, $match)) {
            $values = ['i' => 1, 'v' => 5, 'x' => 10, 'l' => 50, 'c' => 100];
            $total = 0;
            $previous = 0;
            foreach (array_reverse(str_split(strtolower($match[1]))) as $letter) {
                $value = $values[$letter];
                $total += $value < $previous ? -$value : $value;
                $previous = max($previous, $value);
            }
            return $total - 1000000;
        }
        return preg_match('/\d+/', $pages, $match) ? (int) $match[0] : PHP_INT_MAX;
    }

    /**
     * The newest published issue that has articles, for the homepage of a
     * journal whose current issue is still empty.
     *
     * @return array|null [issue, sections]
     */
    protected function saffronFilledIssue($context)
    {
        foreach ($this->saffronIssuesByAge($context) as $issue) {
            $sections = $this->saffronIssueSections($context, $issue);
            if ($this->saffronHasArticles($sections)) {
                return [$issue, $sections];
            }
        }
        return null;
    }

    /** Submissions of the newest issues, so late additions to old issues stay out. */
    protected function saffronNewestByIssue($context, $count)
    {
        $submissions = [];
        foreach ($this->saffronIssuesByAge($context) as $issue) {
            foreach ($this->saffronIssueSections($context, $issue) as $section) {
                foreach ($section['articles'] ?? [] as $submission) {
                    $submissions[] = $submission;
                    if (count($submissions) >= $count) {
                        return $submissions;
                    }
                }
            }
        }
        return $submissions;
    }

    /**
     * Published articles that share the most keywords with this one.
     *
     * @return array [path, title] rows
     */
    protected function saffronRelatedArticles($context, $article, $publication)
    {
        // Leave it to the "recommend" plugins of OJS where they are in use
        if ($this->saffronPluginEnabled('recommendbysimilarityplugin')) {
            return [];
        }
        $keywords = [];
        foreach ((array) $publication->getData('keywords') as $list) {
            foreach ((array) $list as $keyword) {
                $name = is_array($keyword) ? ($keyword['name'] ?? '') : $keyword;
                $name = mb_strtolower(trim((string) $name));
                if ($name !== '') {
                    $keywords[$name] = true;
                }
            }
        }
        if (!$keywords) {
            return [];
        }

        $db = class_exists('PKP\plugins\Hook')
            ? 'Illuminate\Support\Facades\DB'
            : 'Illuminate\Database\Capsule\Manager';
        $entries = $db::table('submissions as s')
            ->join('controlled_vocabs as v', 'v.assoc_id', '=', 's.current_publication_id')
            ->join('controlled_vocab_entries as e', 'e.controlled_vocab_id', '=', 'v.controlled_vocab_id')
            ->join('controlled_vocab_entry_settings as k', 'k.controlled_vocab_entry_id', '=', 'e.controlled_vocab_entry_id')
            ->where('s.context_id', '=', $context->getId())
            ->where('s.status', '=', 3)
            ->where('s.submission_id', '<>', $article->getId())
            ->where('v.symbolic', '=', 'submissionKeyword')
            ->whereIn('k.setting_name', ['submissionKeyword', 'name'])
            ->select(['s.submission_id', 'k.setting_value'])
            ->get();

        $shared = [];
        foreach ($entries as $entry) {
            $name = mb_strtolower(trim((string) $entry->setting_value));
            if (isset($keywords[$name])) {
                $shared[(int) $entry->submission_id][$name] = true;
            }
        }
        $scores = array_map('count', $shared);
        uksort($scores, function ($a, $b) use ($scores) {
            return [$scores[$b], $b] <=> [$scores[$a], $a];
        });
        return $this->saffronArticleRows($this->saffronLoadSubmissions($context, array_keys($scores), 4));
    }

    /** Published submissions of this journal by id, in the order given. */
    protected function saffronLoadSubmissions($context, $ids, $count)
    {
        $submissions = [];
        foreach ($ids as $id) {
            if (count($submissions) >= $count) {
                break;
            }
            $submission = class_exists('APP\facades\Repo')
                ? \APP\facades\Repo::submission()->get((int) $id)
                : \Services::get('submission')->get((int) $id);
            if ($submission
                && (int) $submission->getData('contextId') === (int) $context->getId()
                && (int) $submission->getData('status') === 3
                && $submission->getCurrentPublication()) {
                $submissions[] = $submission;
            }
        }
        return $submissions;
    }

    /** Whether a generic plugin is installed and enabled. */
    protected function saffronPluginEnabled($name)
    {
        $registry = class_exists('PKP\plugins\PluginRegistry') ? 'PKP\plugins\PluginRegistry' : 'PluginRegistry';
        $plugin = $registry::getPlugin('generic', $name);
        return $plugin && $plugin->getEnabled();
    }

    /** URL of an uploaded image of the journal, or '' if the file is missing. */
    protected function saffronImageUrl($request, $context, $fileName)
    {
        if (!$fileName) {
            return '';
        }
        if (class_exists('APP\file\PublicFileManager')) {
            $manager = new \APP\file\PublicFileManager();
        } else {
            import('classes.file.PublicFileManager');
            $manager = new \PublicFileManager();
        }
        $folder = $manager->getContextFilesPath($context->getId());
        return is_file($folder . '/' . $fileName)
            ? $request->getBaseUrl() . '/' . $folder . '/' . rawurlencode($fileName)
            : '';
    }

    /**
     * Open Graph tags: the title, text and picture that WhatsApp, Facebook
     * and others show for a shared link.
     */
    protected function saffronAddPreview($templateMgr, $request, $context, $page, $description)
    {
        if ($this->saffronPluginEnabled('opengraphplugin')) {
            return;
        }
        $article = $templateMgr->getTemplateVars('article');
        $publication = $templateMgr->getTemplateVars('publication');
        $issue = $templateMgr->getTemplateVars('issue');
        $dispatcher = $request->getDispatcher();
        $type = 'website';
        $images = [];

        if ($page === 'article' && $article && $publication) {
            $type = 'article';
            $title = $publication->getLocalizedTitle();
            $text = $publication->getLocalizedData('abstract');
            $url = $dispatcher->url($request, 'page', null, 'article', 'view', [$article->getBestId()]);
            $cover = $publication->getLocalizedData('coverImage');
            $images[] = is_array($cover) ? ($cover['uploadName'] ?? '') : '';
        } elseif ($page === 'issue' && $issue && $templateMgr->getTemplateVars('publishedSubmissions') !== null) {
            $title = $issue->getIssueIdentification() . ' | ' . $context->getLocalizedName();
            $text = $issue->getLocalizedDescription() ?: $context->getLocalizedData('description');
            $url = $dispatcher->url($request, 'page', null, 'issue', 'view', [$issue->getBestIssueId()]);
        } elseif ($page === '' || $page === 'index') {
            $title = $context->getLocalizedName();
            $text = $description;
            $url = $dispatcher->url($request, 'page', null, 'index');
        } else {
            return;
        }
        if ($issue) {
            $images[] = $issue->getLocalizedCoverImage();
        }
        foreach (['journalThumbnail', 'homepageImage', 'pageHeaderLogoImage'] as $name) {
            $image = $context->getLocalizedData($name);
            $images[] = is_array($image) ? ($image['uploadName'] ?? '') : '';
        }
        $imageUrl = '';
        foreach ($images as $fileName) {
            // These services do not show SVG pictures
            if ($fileName && !preg_match('/\.svg$/i', $fileName)) {
                $imageUrl = $this->saffronImageUrl($request, $context, $fileName);
                if ($imageUrl) {
                    break;
                }
            }
        }

        $plain = function ($html, $length = 0) {
            $html = preg_replace('/<(\/p|br|\/div|\/li|\/h\d)\b[^>]*>/i', ' ', (string) $html);
            $text = html_entity_decode(strip_tags($html), ENT_QUOTES, 'UTF-8');
            $text = trim(preg_replace('/\s+/u', ' ', $text));
            if ($length && mb_strlen($text) > $length) {
                $text = preg_replace('/\s+\S*$/u', '', mb_substr($text, 0, $length)) . '…';
            }
            return $text;
        };
        $tags = [
            'og:type' => $type,
            'og:site_name' => $plain($context->getLocalizedName()),
            'og:title' => $plain($title),
            'og:description' => $plain($text, 200),
            'og:url' => $url,
            'og:image' => $imageUrl,
        ];
        $html = '';
        foreach (array_filter($tags, 'strlen') as $property => $content) {
            $html .= '<meta property="' . $property . '" content="' . htmlspecialchars($content, ENT_QUOTES, 'UTF-8') . '">' . "\n";
        }
        $templateMgr->addHeader('saffronPreview', $html . '<meta name="twitter:card" content="summary">');
    }

    /**
     * Crossmark button and Dimensions citation badge of the article on show.
     * Both need its DOI; the Crossmark script reads it from a meta tag.
     *
     * @return array|null
     */
    protected function saffronBadges($templateMgr)
    {
        $publication = $templateMgr->getTemplateVars('publication');
        if (!$templateMgr->getTemplateVars('article') || !$publication) {
            return null;
        }
        $doi = trim((string) $publication->getStoredPubId('doi'));
        if (!preg_match('/^10\.\d+\/\S+$/', $doi)) {
            return null;
        }
        $crossmark = $this->getOption('crossmark') ?: 'auto';
        $dimensions = $this->getOption('dimensions') ?: 'show';
        if ($crossmark !== 'hide') {
            $templateMgr->addHeader(
                'saffronCrossmark',
                '<meta name="dc.identifier" content="doi:' . htmlspecialchars($doi, ENT_QUOTES, 'UTF-8') . '">'
            );
        }
        return [
            'doi' => $doi,
            'crossmark' => $crossmark === 'hide' ? '' : $crossmark,
            'dimensions' => $dimensions === 'hide' ? '' : $dimensions,
        ];
    }

    /** The issues of an archive page, grouped by year, newest year first. */
    protected function saffronArchive($issues)
    {
        $groups = [];
        foreach ($issues as $issue) {
            $year = (int) ($issue->getYear() ?: substr((string) $issue->getDatePublished(), 0, 4));
            $groups[$year]['year'] = $year;
            $groups[$year]['issues'][] = ['issue' => $issue, 'hasCover' => $this->saffronHasCover($issue)];
        }
        krsort($groups);
        return $groups;
    }

    /**
     * The journal name in two parts for the banner. A name like
     * "Refleksi: Jurnal Penelitian Tindakan" with "Refleksi" as its acronym
     * is not repeated in full below the acronym.
     */
    protected function saffronBrand($context)
    {
        $name = trim((string) $context->getLocalizedName());
        $acronym = trim((string) $context->getLocalizedData('acronym'));
        if ($acronym === '' || mb_strtolower($acronym) === mb_strtolower($name)) {
            return ['acronym' => '', 'name' => $name];
        }
        $rest = preg_replace('/^' . preg_quote($acronym, '/') . '\s*[:\-\x{2013}\x{2014}|]\s*/iu', '', $name);
        return ['acronym' => $acronym, 'name' => $rest !== null && $rest !== '' ? $rest : $name];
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
