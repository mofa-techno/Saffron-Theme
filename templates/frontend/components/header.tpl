{**
 * plugins/themes/saffron/templates/frontend/components/header.tpl
 *
 * Saffron theme: site header, made of a white utility bar, the journal
 * masthead (title or logo) and the menu bar with its search box.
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
		{* The homepage always has a side rail, see footer.tpl *}
		{assign var="hasSidebar" value=1}
	{/if}
	{if $saffron.latest}
		{assign var="hasSidebar" value=1}
	{/if}
	{if $isFullWidth && !$sfHome}
		{assign var="hasSidebar" value=0}
	{/if}
	{capture assign="homeUrl"}{url page="index"}{/capture}
	{capture assign="sfSubmitUrl"}{url page="about" op="submissions"}{/capture}
	{capture assign="sfSearchUrl"}{url page="search" escape=false}{/capture}
	{assign var="sfSearchParams" value=[]}
	{$sfSearchUrl|parse_url:$smarty.const.PHP_URL_QUERY|default:""|parse_str:$sfSearchParams}
	{* A logo that is really a wide banner image gets the full page width *}
	{assign var="sfWideLogo" value=false}
	{if $displayPageHeaderLogo && $displayPageHeaderLogo.height|intval > 0 && $displayPageHeaderLogo.width|intval >= 700 && $displayPageHeaderLogo.width / $displayPageHeaderLogo.height >= 3.5}
		{assign var="sfWideLogo" value=true}
	{/if}
	{* Banner colour behind the title; "auto" puts an uploaded logo on white *}
	{assign var="sfMasthead" value=$saffron.masthead}
	{if $sfMasthead !== 'color' && $sfMasthead !== 'light'}
		{if $displayPageHeaderLogo && !$sfWideLogo}{assign var="sfMasthead" value="light"}{else}{assign var="sfMasthead" value="color"}{/if}
	{/if}
{/strip}
<!DOCTYPE html>
<html lang="{$currentLocale|replace:"_":"-"}" xml:lang="{$currentLocale|replace:"_":"-"}">
{if !$pageTitleTranslated}{capture assign="pageTitleTranslated"}{translate key=$pageTitle}{/capture}{/if}
{include file="frontend/components/headerHead.tpl"}
<body data-journal="{if $currentContext}{$currentContext->getLocalizedName()|escape}{/if}" data-label-contents="{translate|escape key="plugins.themes.saffron.articleContents"}" data-label-notes="{translate|escape key="plugins.themes.saffron.authorNotes"}" data-label-cite="{translate|escape key="plugins.themes.saffron.cite"}" data-label-share="{translate|escape key="plugins.themes.saffron.share"}" data-label-copy="{translate|escape key="plugins.themes.saffron.copyLink"}" data-label-copied="{translate|escape key="plugins.themes.saffron.linkCopied"}" class="saffron{if $currentContext && $currentContext->getData('publishingMode')|intval === 0} sf-open-access{/if} pkp_page_{$requestedPage|escape|default:"index"} pkp_op_{$requestedOp|escape|default:"index"}{if $showingLogo} has_site_logo{/if}{if $sfHome} sf-is-home{/if}" dir="{$currentLocaleLangDir|escape|default:"ltr"}">

	<div class="pkp_structure_page">

		<header class="sf-header" id="headerNavigationContainer" role="banner">
			{include file="frontend/components/skipLinks.tpl"}

			{* Utility bar *}
			<div class="sf-topbar">
				<div class="sf-container sf-topbar__inner">
					<p class="sf-topbar__text">
						{if $saffron.topbarText}
							{$saffron.topbarText|escape}
						{elseif $currentContext && $currentContext->getData('publisherInstitution')}
							{$currentContext->getData('publisherInstitution')|escape}
						{elseif $currentContext}
							{$saffron.issnText|escape}
						{/if}
					</p>
					<div class="sf-topbar__links">
						{load_menu name="user" id="sfNavigationUser" ulClass="sf-usermenu" liClass="profile"}
					</div>
				</div>
			</div>

			{* Journal masthead *}
			<div class="sf-masthead sf-masthead--{$sfMasthead}{if $sfWideLogo} sf-masthead--wide{/if}">
				<div class="sf-container sf-masthead__inner">
					<div class="sf-masthead__main">
						<{if $sfHome}h1{else}div{/if} class="sf-brand pkp_site_name">
							{if $displayPageHeaderLogo}
								<a href="{$homeUrl}" class="sf-brand__logo is_img">
									<img src="{$publicFilesDir}/{$displayPageHeaderLogo.uploadName|escape:"url"}" width="{$displayPageHeaderLogo.width|escape}" height="{$displayPageHeaderLogo.height|escape}" alt="{if $displayPageHeaderLogo.altText != ''}{$displayPageHeaderLogo.altText|escape}{elseif $displayPageHeaderTitle}{$displayPageHeaderTitle|escape}{elseif $currentContext}{$currentContext->getLocalizedName()|escape}{/if}" />
								</a>
							{elseif $saffron.brand && $saffron.brand.acronym}
								<a href="{$homeUrl}" class="sf-brand__text is_text">
									<span class="sf-brand__acronym">{$saffron.brand.acronym|escape}</span>
									<span class="sf-brand__name">{$saffron.brand.name|escape}</span>
								</a>
							{elseif $displayPageHeaderTitle}
								<a href="{$homeUrl}" class="sf-brand__text is_text">{$displayPageHeaderTitle|escape}</a>
							{else}
								<a href="{$homeUrl}" class="sf-brand__text is_text">{$siteTitle|escape|default:$applicationName}</a>
							{/if}
						</{if $sfHome}h1{else}div{/if}>
					</div>
					{if $currentContext && !$sfWideLogo && ($saffron.heroTagline || $saffron.heroInfo)}
						<div class="sf-masthead__meta">
							{if $saffron.heroTagline}<p class="sf-masthead__tagline">{$saffron.heroTagline|escape}</p>{/if}
							{foreach from=$saffron.heroInfoParts item=part}<p>{$part|escape}</p>{/foreach}
						</div>
					{/if}
				</div>
			</div>

			{* Menu bar *}
			<div class="sf-navbar">
				<div class="sf-container sf-navbar__inner">
					<button type="button" class="sf-nav-toggle" aria-controls="sfNav" aria-expanded="false">
						<i class="bi bi-list" aria-hidden="true"></i>
						<span>{translate key="plugins.themes.saffron.menu"}</span>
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
							<a class="sf-nav__cta" href="{$sfSubmitUrl}">{translate key="plugins.themes.saffron.submitPaper"}</a>
						{/if}
					</nav>

					{if $currentContext}
						<form class="sf-search" method="get" action="{$sfSearchUrl|strtok:"?"|escape}" role="search">
							{foreach from=$sfSearchParams key=paramKey item=paramValue}
								<input type="hidden" name="{$paramKey|escape}" value="{$paramValue|escape}">
							{/foreach}
							<label class="pkp_screen_reader" for="sfSearchQuery">{translate key="plugins.themes.saffron.searchJournal"}</label>
							<input type="search" id="sfSearchQuery" name="query" placeholder="{translate|escape key="plugins.themes.saffron.searchJournal"}">
							<button type="submit"><i class="bi bi-search" aria-hidden="true"></i><span class="pkp_screen_reader">{translate key="plugins.themes.saffron.search"}</span></button>
						</form>
					{/if}
				</div>
			</div>
		</header>

		{* Wrapper for page content and sidebars *}
		<div class="pkp_structure_content sf-container{if $hasSidebar} has_sidebar{/if}">
			<div class="pkp_structure_main" role="main">
				<a id="pkp_content_main"></a>
