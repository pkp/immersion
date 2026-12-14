<?php

/**
 * @file plugins/themes/immersion/ImmersionThemePlugin.php
 *
 * Copyright (c) 2014-2026 Simon Fraser University
 * Copyright (c) 2003-2026 John Willinsky
 * Distributed under the GNU GPL v3. For full terms see the file docs/COPYING.
 *
 * @class ImmersionThemePlugin
 * @ingroup plugins_themes_immersion
 *
 * @brief Immersion theme
 */

use APP\core\Request;
use APP\facades\Repo;
use APP\issue\Issue;
use APP\journal\enums\JournalContentOption;
use APP\section\Section;
use APP\template\TemplateManager;
use PKP\config\Config;
use PKP\context\Context;
use PKP\db\DAORegistry;
use PKP\facades\Locale;
use PKP\plugins\Hook;
use PKP\plugins\ThemePlugin;
use PKP\plugins\PluginSettingsDAO;
use PKP\template\PKPTemplateManager;

class ImmersionThemePlugin extends ThemePlugin
{
    public function init()
    {

        // Adding styles (JQuery UI, Bootstrap, Tag-it)
        $this->addStyle('app-css', 'resources/dist/app.min.css');
        $this->addStyle('less', 'resources/less/import.less');

        // Styles for HTML galleys
        $this->addStyle('htmlGalley', 'templates/plugins/generic/htmlArticleGalley/css/default.less', ['contexts' => 'htmlGalley']);

        // Adding scripts (JQuery, Popper, Bootstrap, JQuery UI, Tag-it, Theme's JS)
        $this->addScript('app-js', 'resources/dist/app.min.js');

        // Add navigation menu areas for this theme
        $this->addMenuArea(['primary', 'user']);

        // Option to show section description on the journal's homepage; turned off by default
        $this->addOption('sectionDescriptionSetting', 'FieldOptions', [
            'label' => __('plugins.themes.immersion.options.sectionDescription.label'),
            'description' => __('plugins.themes.immersion.options.sectionDescription.description'),
            'type' => 'radio',
            'options' => [
                [
                    'value' => 'disable',
                    'label' => __('plugins.themes.immersion.options.sectionDescription.disable'),
                ],
                [
                    'value' => 'enable',
                    'label' => __('plugins.themes.immersion.options.sectionDescription.enable'),
                ],
            ],
            'default' => 'disable',
        ]);

        $this->addOption('journalDescription', 'FieldOptions', [
            'label' => __('plugins.themes.immersion.options.journalDescription.label'),
            'description' => __('plugins.themes.immersion.options.journalDescription.description'),
            'type' => 'radio',
            'options' => [
                [
                    'value' => 0,
                    'label' => __('plugins.themes.immersion.options.journalDescription.disable'),
                ],
                [
                    'value' => 1,
                    'label' => __('plugins.themes.immersion.options.journalDescription.enable'),
                ],
            ],
            'default' => 0,
        ]);

        $this->addOption('journalDescriptionColour', 'FieldColor', [
            'label' => __('plugins.themes.immersion.options.journalDescriptionColour.label'),
            'description' => __('plugins.themes.immersion.options.journalDescriptionColour.description'),
            'default' => '#000',
        ]);

        $this->addOption('immersionAnnouncementsColor', 'FieldColor', [
            'label' => __('plugins.themes.immersion.announcements.colorPick'),
            'default' => '#000',
        ]);

        $this->addOption('abstractsOnIssuePage', 'FieldOptions', [
            'type' => 'radio',
            'label' => __('plugins.themes.immersion.option.abstractsOnIssuePage.label'),
            'description' => __('plugins.themes.immersion.option.abstractsOnIssuePage.description'),
            'tooltip' => __('plugins.themes.immersion.option.abstractsOnIssuePage.tooltip'),
            'options' => [
                [
                    'value' => 'noAbstracts',
                    'label' => __('plugins.themes.immersion.option.abstractsOnIssuePage.noAbstracts'),
                ],
                [
                    'value' => 'fadeoutAbstracts',
                    'label' => __('plugins.themes.immersion.option.abstractsOnIssuePage.fadeoutAbstracts'),
                ],
                [
                    'value' => 'fullAbstracts',
                    'label' => __('plugins.themes.immersion.option.abstractsOnIssuePage.fullAbstracts'),
                ],
            ],
            'default' => 'noAbstracts',
        ]);

        $this->addOption('journalContentOrganization', 'FieldOptions', [
            'label' => __('manager.setup.journalContentOrganization'),
            'description' => __('manager.setup.journalContentOrganization.description'),
            'options' => JournalContentOption::getOptions(),
            'default' => JournalContentOption::default(),
        ]);

        // Add usage stats display options
        $this->addOption('displayStats', 'FieldOptions', [
            'type' => 'radio',
            'label' => __('plugins.themes.immersion.option.displayStats.label'),
            'options' => [
                [
                    'value' => 'none',
                    'label' => __('plugins.themes.immersion.option.displayStats.none'),
                ],
                [
                    'value' => 'bar',
                    'label' => __('plugins.themes.immersion.option.displayStats.bar'),
                ],
                [
                    'value' => 'line',
                    'label' => __('plugins.themes.immersion.option.displayStats.line'),
                ],
            ],
            'default' => 'none',
        ]);

        // Additional data to the templates
        Hook::add('TemplateManager::display', [$this, 'addIssueTemplateData']);
        Hook::add('TemplateManager::display', [$this, 'addSiteWideData']);
        Hook::add('TemplateManager::display', [$this, 'homepageAnnouncements']);
        Hook::add('TemplateManager::display', [$this, 'homepageJournalDescription']);
        Hook::add('issueform::display', [$this, 'addToIssueForm']);

        // add abstract fade-out styles
        Hook::add('TemplateManager::display', [$this, 'addStyles']);

        // Additional variable for the issue form
        Hook::add('Schema::get::issue', [$this, 'addToSchema']);
        Hook::add('issueform::initdata', [$this, 'initDataIssueFormFields']);
        Hook::add('issueform::readuservars', [$this, 'readIssueFormFields']);
        Hook::add('issueform::execute', [$this, 'executeIssueFormFields']);
        Hook::add(
            'Templates::Editor::Issues::IssueData::AdditionalMetadata',
            [$this, 'callbackTemplateIssueForm']
        );

        // Give the Vue components on the article page the theme's button and form styles
        Hook::add('TemplateManager::display', [$this, 'addVueComponentStyles']);
    }

    /**
     * Get the display name of this theme
     */
    public function getDisplayName(): string
    {
        return __('plugins.themes.immersion.name');
    }

    /**
     * Get the description of this plugin
     */
    public function getDescription(): string
    {
        return __('plugins.themes.immersion.description');
    }

    /**
     * @param $hookname string
     * @param $args array [
     * @option TemplateManager
     * @option string relative path to the template
     * ]
     * @brief Add section-specific data to the indexJournal and issue templates
     */

    public function addIssueTemplateData($hookname, $args)
    {
        $templateMgr = $args[0]; /** @var TemplateManager $templateMgr */
        $template = $args[1];
        $request = $this->getRequest(); /** @var Request $request */

        if ($template !== 'frontend/pages/issue.tpl' && $template !== 'frontend/pages/indexJournal.tpl') {
            return false;
        }

        $context = $request->getContext(); /** @var Context $context */
        $contextId = $context->getId();

        /** @var Issue $issue */
        if ($template === 'frontend/pages/indexJournal.tpl') {
            $issue = Repo::issue()->getCurrent($contextId);
        } else {
            $issue = $templateMgr->getTemplateVars('issue');
        }

        if (!$issue) {
            return false;
        }

        $publishedSubmissionsInSection = $templateMgr->getTemplateVars('publishedSubmissions');

        // we need to set this even if no section colors are set
        $templateMgr->assign([
            'showAbstractsOnIssuePage' => $this->getOption('abstractsOnIssuePage')
        ]);

        // Section color
        $immersionSectionColors = $issue->getData('immersionSectionColor');
        if (empty($immersionSectionColors)) {
            return false;
        } // Section background colors aren't set

        // pkp/pkp-lib#11974
        foreach ($immersionSectionColors as $sectionId => $sectionColor) {
            $sectionColor = $this->getSixDigitColour($sectionColor);
            if ($sectionColor === null) {
                unset($immersionSectionColors[$sectionId]);
            } else {
                $immersionSectionColors[$sectionId] = $sectionColor;
            }
        }

        // No articles are listed, e.g. when the journal's publishing mode is "none"
        if (!is_array($publishedSubmissionsInSection)) {
            return false;
        }

        $sections = Repo::section()->getByIssueId($issue->getId());
        $lastSectionColor = null;

        // Section description; check if this option and BrowseBySection plugin is enabled
        $sectionDescriptionSetting = $this->getOption('sectionDescriptionSetting');
        $pluginSettingsDAO = DAORegistry::getDAO('PluginSettingsDAO'); /** @var PluginSettingsDAO $pluginSettingsDAO */
        $browseBySectionSettings = $pluginSettingsDAO->getPluginSettings($contextId, 'browsebysectionplugin');
        $isBrowseBySectionEnabled = false;
        if (!empty($browseBySectionSettings) && array_key_exists('enabled', $browseBySectionSettings) && $browseBySectionSettings['enabled']) {
            $isBrowseBySectionEnabled = true;
        }

        $locale = Locale::getLocale();
        foreach ($publishedSubmissionsInSection as $sectionId => $publishedArticlesBySection) {
            foreach ($sections as $section) { /** @var Section $section */
                if ($section->getId() == $sectionId) {
                    // Set section and its background color
                    $sectionColor = $immersionSectionColors[$sectionId] ?? null;
                    $publishedSubmissionsInSection[$sectionId]['section'] = $section;
                    $publishedSubmissionsInSection[$sectionId]['sectionColor'] = $sectionColor;

                    // Check if section background color is dark
                    $isSectionDark = false;
                    if ($sectionColor && $this->isColourDark($sectionColor)) {
                        $isSectionDark = true;
                    }
                    $publishedSubmissionsInSection[$sectionId]['isSectionDark'] = $isSectionDark;

                    // Section description
                    if ($sectionDescriptionSetting == 'enable' && $isBrowseBySectionEnabled && $section->getData('browseByDescription', $locale)) {
                        $publishedSubmissionsInSection[$sectionId]['sectionDescription'] = $section->getData('browseByDescription', $locale);
                    }

                    // Need only the color of the last section that contains articles
                    if (!empty($publishedSubmissionsInSection[$sectionId]['articles']) && $sectionColor) {
                        $lastSectionColor = $sectionColor;
                    }
                }
            }
        }

        $templateMgr->assign([
            'publishedSubmissions' => $publishedSubmissionsInSection,
            'lastSectionColor' => $lastSectionColor
        ]);
    }

    /**
     * @param $hookname string
     * @param $args array [
     * @option TemplateManager
     * @option string relative path to the template
     * ]
     * @return boolean|void
     * @brief background color for announcements section on the journal index page
     */
    public function homepageAnnouncements($hookname, $args)
    {

        $templateMgr = $args[0];
        $template = $args[1];

        if ($template !== 'frontend/pages/indexJournal.tpl') {
            return false;
        }

        $request = $this->getRequest();
        $journal = $request->getJournal();

        // Announcements on index journal page
        $announcementsIntro = $journal->getLocalizedData('announcementsIntroduction');
        $immersionAnnouncementsColor = $this->getSixDigitColour($this->getOption('immersionAnnouncementsColor')); // pkp/pkp-lib#11974

        $isAnnouncementDark = false;
        if ($immersionAnnouncementsColor && $this->isColourDark($immersionAnnouncementsColor)) {
            $isAnnouncementDark = true;
        }

        $templateMgr->assign([
            'announcementsIntroduction' => $announcementsIntro,
            'isAnnouncementDark' => $isAnnouncementDark,
            'immersionAnnouncementsColor' => $immersionAnnouncementsColor
        ]);
    }

    /**
     * @param $hookname string
     * @param $args array [
     * @option TemplateManager
     * @option string relative path to the template
     * ]
     * @return void
     * @brief Assign additional data to Smarty templates
     */
    public function addSiteWideData($hookname, $args)
    {
        $templateMgr = $args[0];

        $request = $this->getRequest();
        $journal = $request->getJournal();

        if (!defined('SESSION_DISABLE_INIT')) {
            // Check locales
            if ($journal) {
                $locales = $journal->getSupportedLocaleNames();
            } else {
                $locales = $request->getSite()->getSupportedLocaleNames();
            }

            // Load login form
            $loginUrl = $request->url(null, 'login', 'signIn');
            if (Config::getVar('security', 'force_login_ssl')) {
                $loginUrl = preg_replace('/^http:/u', 'https:', $loginUrl);
            }

            if ($request->getContext()) {
                $templateMgr->assign('immersionHomepageImage', $journal->getLocalizedData('homepageImage'));
            }

            // The login modal can't show a captcha, so it isn't used when login requires one
            $isLoginCaptchaEnabled = (Config::getVar('captcha', 'recaptcha') && Config::getVar('captcha', 'captcha_on_login'))
                || (Config::getVar('captcha', 'altcha') && Config::getVar('captcha', 'altcha_on_login'));

            $templateMgr->assign([
                'languageToggleLocales' => $locales,
                'loginUrl' => $loginUrl,
                'isLoginCaptchaEnabled' => $isLoginCaptchaEnabled,
            ]);
        }
    }

    /**
     * @param $hookname string
     * @param $args array [
     * @option TemplateManager
     * @option string relative path to the template
     * ]
     * @return boolean|void
     * @brief Show Journal Description on the journal landing page depending on theme settings
     */
    public function homepageJournalDescription($hookName, $args)
    {
        $templateMgr = $args[0];
        $template = $args[1];

        if ($template != "frontend/pages/indexJournal.tpl") {
            return false;
        }

        $journalDescriptionColour = $this->getSixDigitColour($this->getOption('journalDescriptionColour')); // pkp/pkp-lib#11974
        $isJournalDescriptionDark = false;
        if ($journalDescriptionColour && $this->isColourDark($journalDescriptionColour)) {
            $isJournalDescriptionDark = true;
        }

        $templateMgr->assign([
            'showJournalDescription' => $this->getOption('journalDescription'),
            'journalDescriptionColour' => $journalDescriptionColour,
            'isJournalDescriptionDark' => $isJournalDescriptionDark
        ]);
    }

    /**
     * Add section settings to IssueDAO
     *
     * @param $hookName string
     * @param $args array [
     * @option IssueDAO
     * @option array List of additional fields
     * ]
     */
    public function addToSchema($hookName, $args)
    {
        $schema = $args[0];
        $prop = '{
            "type": "array",
			"multilingual": false,
			"apiSummary": true,
			"validation": [
				"nullable"
			],
			"items": {
				"type": "string"
			}
        }';
        $schema->properties->{'immersionSectionColor'} = json_decode($prop);
    }


    /**
     * Initialize data when form is first loaded
     *
     * @param $hookName string `issueform::initData`
     * @parram $args array [
     * @option IssueForm
     * ]
     */
    public function initDataIssueFormFields($hookName, $args)
    {
        $issueForm = $args[0];
        $issueForm->setData('immersionSectionColor', $issueForm->issue->getData('immersionSectionColor'));
    }

    /**
     * Read user input from additional fields in the issue editing form
     *
     * A section's color is only saved when its "use a background color"
     * checkbox is checked, because a color input can't be left empty.
     * Section colors that are not valid hex colors are discarded.
     *
     * @param $hookName string `issueform::readUserVars`
     * @parram $args array [
     * @option IssueForm
     * @option array User vars
     * ]
     */
    public function readIssueFormFields($hookName, $args)
    {
        $issueForm = & $args[0];
        $request = $this->getRequest();

        $immersionSectionColors = [];
        $enabledSectionColors = (array) $request->getUserVar('immersionSectionColorEnabled');
        foreach ((array) $request->getUserVar('immersionSectionColor') as $sectionId => $sectionColor) {
            if (empty($enabledSectionColors[$sectionId])) {
                continue;
            }
            $sectionColor = $this->getSixDigitColour($sectionColor); // pkp/pkp-lib#11974
            if ($sectionColor !== null) {
                $immersionSectionColors[(int) $sectionId] = $sectionColor;
            }
        }

        $issueForm->setData('immersionSectionColor', $immersionSectionColors);
    }

    /**
     * Save additional fields in the issue editing form
     *
     * @param $hookName string `issueform::execute`
     * @param $args array [
     * @option IssueForm
     * @option Issue
     * @option Request
     * ]
     */
    public function executeIssueFormFields($hookName, $args)
    {
        $issueForm = $args[0];
        $issue = $issueForm->issue;

        // The issueform::execute hook fires twice, once at the start of the
        // method when no issue exists. Only update the object during the
        // second request
        if (!$issue) {
            return;
        }

        $issue->setData('immersionSectionColor', $issueForm->getData('immersionSectionColor'));
    }

    /**
     * Add variables to the issue editing form
     *
     * @param $hookName string `issueform::display`; see fetch()
     * @param $args array [
     * @option IssueForm
     * ]
     */
    public function addToIssueForm($hookName, $args)
    {
        $issueForm = $args[0];

        // Display only if available as per IssueForm::fetch()
        if ($issueForm->issue) {
            $request = $this->getRequest();

            /** @var Section[] $sections */
            $sections = Repo::section()->getByIssueId($issueForm->issue->getId())->all();

            $templateMgr = TemplateManager::getManager($request);

            $templateMgr->assign('sections', $sections);
        }
    }

    /**
     * Add variables to the issue editing form
     *
     * @param $hookName string
     * @param $args array [
     * @option TemplateManager
     * @option string
     * ]
     */
    public function callbackTemplateIssueForm($hookName, $args)
    {
        $templateMgr = $args[1];
        $output = & $args[2];
        $output .= $templateMgr->fetch($this->getTemplateResource('issueForm.tpl'));
    }

    /**
     * Get all defined section colors indexed by 'issueId_sectionId'
     */
    public function addStyles($hookname, $args)
    {

        $templateMgr = $args[0];
        $template = $args[1];

        $templates = ["frontend/pages/issue.tpl", "frontend/pages/indexJournal.tpl"];
        if (!in_array($template, $templates)) {
            return false;
        }

        // For the abstract fade-out effect we require a css class for each section color
        $cssOutput = '';
        $issue = $templateMgr->getTemplateVars('issue');
        if ($issue && $issue->getData('immersionSectionColor')) {
            foreach ($issue->getData('immersionSectionColor') as $sectionIndex => $sectionColor) {
                    $sectionColor = $this->getSixDigitColour($sectionColor); // pkp/pkp-lib#11974
                    if ($sectionColor === null) {
                        continue;
                    }
                    $sectionIndex = (int) $sectionIndex;
                    $cssOutput .= ".article__abstract-fadeout-{$sectionIndex}::after {\n";
                    $cssOutput .= "  background: linear-gradient(to bottom, rgba(255, 255, 255, 0) 0%, {$sectionColor} 100%);\n";
                    $cssOutput .= "}\n\n";
            }

            $templateMgr->addStyleSheet(
                'fadeout',
                $cssOutput,
                [
                    'contexts' => 'frontend',
                    'inline' => true,
                    'priority' => PKPTemplateManager::STYLE_SEQUENCE_LAST,
                ]
            );
        }
    }

    /**
     * Get a hex colour in its six-digit form, expanding a three-digit one
     * (#fff to #ffffff), as isColourDark() only reads six digits
     *
     * @return ?string The colour, or null if it isn't a three- or six-digit hex colour
     */
    private function getSixDigitColour(mixed $colour): ?string
    {
        if (!is_string($colour) || !preg_match('/^#([0-9a-fA-F]{3}|[0-9a-fA-F]{6})$/D', $colour)) {
            return null;
        }
        return strlen($colour) === 4
            ? '#' . $colour[1] . $colour[1] . $colour[2] . $colour[2] . $colour[3] . $colour[3]
            : $colour;
    }

    /**
     * Give the Vue components on the article page the theme's button and form styles
     *
     * @param string $hookName TemplateManager::display
     * @param array $args [TemplateManager, string $template, ?string $output]
     */
    public function addVueComponentStyles(string $hookName, array $args): bool
    {
        if ($args[1] === 'frontend/pages/article.tpl') {
            $args[0]->addVueComponentStyles([
                'PkpCommentsNewSubmit' => ['root' => 'btn btn-primary mt-2'],
                'PkpCommentsNewInput' => ['PkpTextarea' => ['element' => 'form-control', 'label' => 'visually-hidden']],
                'PkpCommentsLogInto' => ['root' => 'btn btn-primary'],
                'PkpCommentsShowMore' => ['root' => 'btn btn-primary'],
                'PkpCommentReportDialogReasonInput' => ['PkpTextarea' => ['element' => 'form-control']],
                'PkpDialog' => ['PkpButton' => ['root' => 'btn btn-secondary']],
            ]);
        }
        return Hook::CONTINUE;
    }
}
