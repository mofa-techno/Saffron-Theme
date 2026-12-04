{**
 * plugins/themes/saffron/templates/frontend/components/header.tpl
 *
 * Saffron theme: site header (top bar, navigation bar) and, on the journal
 * homepage, the hero section.
 *
 * @uses $isFullWidth bool Should this page be displayed without sidebars?
 * @uses $saffron array Data prepared by SaffronThemeTrait::saffronLoadTemplateData()
 *}
{strip}
	{assign var="showingLogo" value=true}
	{if !$displayPageHeaderLogo}
		{assign var="showingLogo" value=false}
	{/if}
	{assign var="sfHome" value=false}
	{if $saffron && $saffron.isHome}
		{assign var="sfHome" value=true}
		{assign var="hasSidebar" value=0}
	{/if}
	{if $isFullWidth}
		{assign var="hasSidebar" value=0}
	{/if}
	{capture assign="homeUrl"}{url page="index"}{/capture}
	{capture assign="sfSubmitUrl"}{url page="about" op="submissions"}{/capture}
	{if $saffron.cfpUrl}
		{assign var="sfCfpUrl" value=$saffron.cfpUrl}
	{else}
		{capture assign="sfCfpUrl"}{url page="announcement"}{/capture}
	{/if}
{/strip}
<!DOCTYPE html>
<html lang="{$currentLocale|replace:"_":"-"}" xml:lang="{$currentLocale|replace:"_":"-"}">
{if !$pageTitleTranslated}{capture assign="pageTitleTranslated"}{translate key=$pageTitle}{/capture}{/if}
{include file="frontend/components/headerHead.tpl"}
<body class="saffron pkp_page_{$requestedPage|escape|default:"index"} pkp_op_{$requestedOp|escape|default:"index"}{if $showingLogo} has_site_logo{/if}{if $sfHome} sf-is-home{/if}" dir="{$currentLocaleLangDir|escape|default:"ltr"}">

	<div class="pkp_structure_page">

		<header class="sf-header" id="headerNavigationContainer" role="banner">
			{include file="frontend/components/skipLinks.tpl"}

			{* Top bar *}
			<div class="sf-topbar">
				<div class="sf-container sf-topbar__inner">
					<p class="sf-topbar__text">
						{if $saffron.topbarText}
							<i class="bi bi-fire" aria-hidden="true"></i> {$saffron.topbarText|escape}
						{elseif $currentContext && $saffron.issnText}
							<i class="bi bi-journal-bookmark" aria-hidden="true"></i> {$saffron.issnText|escape}
						{/if}
					</p>
					<div class="sf-topbar__links">
						{if $currentContext}
							<a href="{$sfCfpUrl|escape}"><i class="bi bi-megaphone" aria-hidden="true"></i> {translate key="plugins.themes.saffron.callForPapers"}</a>
							{if $requestedPage !== 'search'}
								<a href="{url page="search"}"><i class="bi bi-search" aria-hidden="true"></i> {translate key="plugins.themes.saffron.search"}</a>
							{/if}
						{/if}
						{load_menu name="user" id="sfNavigationUser" ulClass="sf-usermenu" liClass="profile"}
					</div>
				</div>
			</div>

			{* Logo and main menu *}
			<div class="sf-navbar">
				<div class="sf-container sf-navbar__inner">
					<div class="sf-brand pkp_site_name">
						{if $displayPageHeaderLogo}
							<a href="{$homeUrl}" class="sf-brand__logo is_img">
								<img src="{$publicFilesDir}/{$displayPageHeaderLogo.uploadName|escape:"url"}" width="{$displayPageHeaderLogo.width|escape}" height="{$displayPageHeaderLogo.height|escape}" alt="{if $displayPageHeaderLogo.altText != ''}{$displayPageHeaderLogo.altText|escape}{elseif $displayPageHeaderTitle}{$displayPageHeaderTitle|escape}{/if}" />
							</a>
						{elseif $displayPageHeaderTitle}
							<a href="{$homeUrl}" class="sf-brand__text is_text">{$displayPageHeaderTitle|escape}</a>
						{else}
							<a href="{$homeUrl}" class="sf-brand__text is_text">{$siteTitle|escape|default:$applicationName}</a>
						{/if}
					</div>

					<button type="button" class="sf-nav-toggle" aria-controls="sfNav" aria-expanded="false">
						<i class="bi bi-list" aria-hidden="true"></i>
						<span class="pkp_screen_reader">{translate key="plugins.themes.saffron.menu"}</span>
					</button>

					<nav class="sf-nav" id="sfNav" aria-label="{translate|escape key="common.navigation.site"}" data-submenu-label="{translate|escape key="plugins.themes.saffron.toggleSubmenu"}">
						<a id="siteNav"></a>
						{load_menu name="primary" id="sfNavigationPrimary" ulClass="sf-menu"}
						{if $currentContext && $saffron.sinta}
							<ul class="sf-menu sf-menu--sinta">
								<li class="sf-sinta">
									<a href="{if $saffron.sinta.url}{$saffron.sinta.url|escape}{else}{$saffron.sinta.certificateUrl|escape}{/if}" target="_blank" rel="noopener">
										<i class="bi bi-award" aria-hidden="true"></i>
										{translate key="plugins.themes.saffron.sinta.menu"}
										{if $saffron.sinta.grade}<span class="sf-sinta__grade">{$saffron.sinta.grade|escape}</span>{/if}
									</a>
									<ul>
										{if $saffron.sinta.grade || $saffron.sinta.decree}
											<li class="sf-sinta__info">
												{if $saffron.sinta.grade}
													<strong>{translate key="plugins.themes.saffron.sinta.accredited" grade=$saffron.sinta.grade|escape}</strong>
												{/if}
												{if $saffron.sinta.decree}
													<span>{$saffron.sinta.decree|escape}</span>
												{/if}
											</li>
										{/if}
										{if $saffron.sinta.url}
											<li><a href="{$saffron.sinta.url|escape}" target="_blank" rel="noopener"><i class="bi bi-box-arrow-up-right" aria-hidden="true"></i> {translate key="plugins.themes.saffron.sinta.profile"}</a></li>
										{/if}
										{if $saffron.sinta.certificateUrl}
											<li><a href="{$saffron.sinta.certificateUrl|escape}" target="_blank" rel="noopener"><i class="bi bi-file-earmark-check" aria-hidden="true"></i> {translate key="plugins.themes.saffron.sinta.certificate"}</a></li>
										{/if}
									</ul>
								</li>
							</ul>
						{/if}
						{if $currentContext}
							<a class="sf-btn sf-nav__cta" href="{$sfSubmitUrl}">
								<i class="bi bi-cloud-arrow-up" aria-hidden="true"></i> {translate key="plugins.themes.saffron.submitPaper"}
							</a>
						{/if}
					</nav>
				</div>
			</div>
		</header>

		{* Hero (journal homepage only) *}
		{if $sfHome}
			<section class="sf-hero">
				<div class="sf-container sf-hero__inner">
					<h1 class="sf-hero__title">{$currentContext->getLocalizedName()|escape}</h1>
					{if $saffron.heroTagline}
						<p class="sf-hero__tagline">{$saffron.heroTagline|escape}</p>
					{/if}
					{if $saffron.heroInfo}
						<p class="sf-hero__meta">
							<i class="bi bi-patch-check" aria-hidden="true"></i> {$saffron.heroInfo|escape}
						</p>
					{/if}
					{if $saffron.sinta && ($saffron.sinta.logo || $saffron.sinta.grade)}
						<div class="sf-hero__sinta">
							<a class="sf-sinta-badge" href="{if $saffron.sinta.url}{$saffron.sinta.url|escape}{else}{$saffron.sinta.certificateUrl|escape}{/if}" target="_blank" rel="noopener">
								{if $saffron.sinta.logo}
									<img class="sf-sinta-badge__logo" src="{$saffron.sinta.logo|escape}" alt="SINTA">
								{else}
									<span class="sf-sinta-badge__mark" aria-hidden="true"><small>SINTA</small>{$saffron.sinta.grade|escape}</span>
								{/if}
								<span class="sf-sinta-badge__text">
									<strong>
										{if $saffron.sinta.grade}
											{translate key="plugins.themes.saffron.sinta.accredited" grade=$saffron.sinta.grade|escape}
										{else}
											{translate key="plugins.themes.saffron.sinta.indexed"}
										{/if}
									</strong>
									{if $saffron.sinta.decree}
										<span>{$saffron.sinta.decree|escape}</span>
									{/if}
								</span>
								<i class="bi bi-box-arrow-up-right sf-sinta-badge__go" aria-hidden="true"></i>
							</a>
						</div>
					{/if}
					<div class="sf-hero__actions">
						<a class="sf-btn sf-btn--lg" href="{$sfSubmitUrl}">{translate key="plugins.themes.saffron.submitPaper"}</a>
						<a class="sf-btn-ghost" href="{$sfCfpUrl|escape}">
							<i class="bi bi-bell" aria-hidden="true"></i>
							<span>{translate key="plugins.themes.saffron.callForPapers"}</span>
						</a>
					</div>
				</div>
			</section>
		{/if}

		{* Wrapper for page content and sidebars *}
		<div class="pkp_structure_content sf-container{if $hasSidebar} has_sidebar{/if}">
			<div class="pkp_structure_main" role="main">
				<a id="pkp_content_main"></a>
