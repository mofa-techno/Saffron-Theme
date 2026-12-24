{**
 * plugins/themes/saffron/templates/frontend/pages/indexJournal.tpl
 *
 * Saffron theme: journal homepage. Each section can be switched off under
 * Website > Appearance > Theme > Homepage sections.
 *
 * @uses $currentContext Journal The journal currently being viewed
 * @uses $homepageImage array Details about the uploaded homepage image
 * @uses $additionalHomeContent string Arbitrary input from the HTML editor
 * @uses $issue Issue Current issue
 * @uses $saffron array Data prepared by SaffronThemeTrait::saffronLoadTemplateData()
 *}
{include file="frontend/components/header.tpl" pageTitleTranslated=$currentContext->getLocalizedName()}

{* Cover: current issue, else the journal thumbnail, else a plain typeset one *}
{assign var="sfCover" value=""}
{assign var="sfThumb" value=$currentContext->getLocalizedData('journalThumbnail')}
{if $issue && $saffron.hasIssueCover}
	{assign var="sfCover" value=$issue->getLocalizedCoverImageUrl()}
{elseif $sfThumb}
	{capture assign="sfCover"}{$publicFilesDir}/{$sfThumb.uploadName|escape:"url"}{/capture}
{/if}
{if $issue}
	{capture assign="sfCoverUrl"}{url page="issue" op="current"}{/capture}
{else}
	{capture assign="sfCoverUrl"}{url page="issue" op="archive"}{/capture}
{/if}

{capture assign="sfSubmitUrl"}{url page="about" op="submissions"}{/capture}

<div class="page_index_journal sf-home">

	{call_hook name="Templates::Index::journal"}

	{* Journal overview: cover beside the key facts *}
	<section class="sf-overview" aria-label="{translate|escape key="plugins.themes.saffron.journalInformation"}">
		<a class="sf-overview__cover" href="{$sfCoverUrl}">
			{if $sfCover}
				<img src="{$sfCover|escape}" alt="{translate|escape key="plugins.themes.saffron.link.currentIssue"}">
			{else}
				<span class="sf-cover-blank">
					<span class="sf-cover-blank__name">{$currentContext->getLocalizedName()|escape}</span>
					{if $issue}<span class="sf-cover-blank__issue">{$issue->getIssueSeries()|escape}</span>{/if}
				</span>
			{/if}
		</a>
		<div class="sf-overview__body">
			{if $issue}
				<p class="sf-overview__label">{translate key="plugins.themes.saffron.link.currentIssue"}</p>
				<h2 class="sf-overview__issue"><a href="{$sfCoverUrl}">{$issue->getIssueIdentification()|strip_unsafe_html}</a></h2>
			{/if}
			{if $saffron.journalInfo}
				<ul class="sf-info">
					{foreach from=$saffron.journalInfo item=row}
						<li>
							{if $row.label}<span class="sf-info__label">{$row.label|escape}</span>{/if}
							<span class="sf-info__value">{if $row.html}{$row.html|strip_unsafe_html}{else}{$row.value|escape}{/if}</span>
						</li>
					{/foreach}
				</ul>
			{/if}
			<p class="sf-overview__links">
				<a href="{url page="about"}">{translate key="plugins.themes.saffron.link.about"}</a>
			</p>
		</div>
	</section>

	{* Current issue *}
	{if $saffron.show.issue && $issue}
		<section class="sf-issue" id="homepageIssue">
			<header class="sf-section-head">
				{if !$saffron.hasIssueArticles && $saffron.filledIssue}
					<h2 class="sf-section-title">{translate key="plugins.themes.saffron.articlesFrom" issue=$saffron.filledIssue->getIssueSeries()|escape}</h2>
				{else}
					<h2 class="sf-section-title">{translate key="plugins.themes.saffron.issueContents"}</h2>
				{/if}
			</header>
			{if $saffron.hasIssueArticles}
				{include file="frontend/objects/issue_toc.tpl" heading="h3"}
			{elseif $saffron.filledIssue}
				{include file="frontend/objects/issue_toc.tpl" heading="h3" issue=$saffron.filledIssue publishedSubmissions=$saffron.filledIssueSections issueGalleys=[]}
			{else}
				<p class="sf-issue__empty">{translate key="plugins.themes.saffron.issueEmpty"}</p>
			{/if}
			<a href="{url page="issue" op="archive"}" class="sf-link-more">
				{translate key="plugins.themes.saffron.viewAllIssues"} <i class="bi bi-arrow-right" aria-hidden="true"></i>
			</a>
		</section>
	{/if}

	{* Call for papers *}
	{if $saffron.show.cfp}
		<section class="sf-cta" id="homepageCallForPapers">
			<h2 class="sf-cta__title">{if $saffron.cfpTitle}{$saffron.cfpTitle|escape}{else}{translate key="plugins.themes.saffron.callForPapers"}{/if}</h2>
			<div class="sf-cta__text">
				{if $saffron.cfpText}
					{$saffron.cfpText|strip_unsafe_html|nl2br}
				{else}
					<p>{translate key="plugins.themes.saffron.cfp.defaultText"}</p>
				{/if}
			</div>
			<div class="sf-cta__actions">
				<a class="sf-btn" href="{$sfSubmitUrl}">{translate key="plugins.themes.saffron.submitPaper"}</a>
				<a class="sf-btn sf-btn--plain" href="{url page="about" op="submissions" anchor="authorGuidelines"}">{translate key="plugins.themes.saffron.link.guidelines"}</a>
				{if $saffron.cfpUrl}
					<a class="sf-btn sf-btn--plain" href="{$saffron.cfpUrl|escape}">{translate key="plugins.themes.saffron.readMore"}</a>
				{/if}
			</div>
		</section>
	{/if}

	{* Announcements *}
	{if $saffron.show.announcements && $saffron.announcements}
		<section class="sf-announcements" id="homepageAnnouncements">
			<header class="sf-section-head">
				<h2 class="sf-section-title">{translate key="plugins.themes.saffron.link.announcements"}</h2>
			</header>
			<div class="sf-announcements__list">
				{foreach from=$saffron.announcements item=announcement}
					{include file="frontend/objects/announcement_summary.tpl" heading="h3"}
				{/foreach}
			</div>
			<a class="sf-link-more" href="{url page="announcement"}">{translate key="plugins.themes.saffron.allAnnouncements"} <i class="bi bi-arrow-right" aria-hidden="true"></i></a>
		</section>
	{/if}

	{* About the journal *}
	{if $saffron.show.about && ($saffron.description || $homepageImage)}
		<section class="sf-about" id="homepageAbout">
			<header class="sf-section-head">
				<h2 class="sf-section-title">{translate key="plugins.themes.saffron.aboutJournal"}</h2>
			</header>
			{if $homepageImage}
				<img class="sf-about__image" src="{$publicFilesDir}/{$homepageImage.uploadName|escape:"url"}" alt="{$homepageImage.altText|escape|default:""}">
			{/if}
			<div class="sf-about__description">
				{$saffron.description}
			</div>
			<a class="sf-link-more" href="{url page="about"}">{translate key="plugins.themes.saffron.readMore"} <i class="bi bi-arrow-right" aria-hidden="true"></i></a>
		</section>
	{/if}

	{* Highlights *}
	{if $saffron.show.features}
		<section class="sf-features" aria-label="{translate|escape key="plugins.themes.saffron.section.features"}">
			<a class="sf-feature" href="{url page="about"}">
				<i class="bi bi-binoculars" aria-hidden="true"></i>
				<span class="sf-feature__title">{translate key="plugins.themes.saffron.feature.peerReview"}</span>
			</a>
			<a class="sf-feature" href="{url page="about"}">
				<i class="bi bi-unlock" aria-hidden="true"></i>
				<span class="sf-feature__title">{translate key="plugins.themes.saffron.feature.openAccess"}</span>
			</a>
			<a class="sf-feature" href="{url page="about" op=$saffron.teamOp}">
				<i class="bi bi-people" aria-hidden="true"></i>
				<span class="sf-feature__title">{translate key="plugins.themes.saffron.feature.editorial"}</span>
			</a>
			<a class="sf-feature" href="{url page="about" op="submissions" anchor="authorGuidelines"}">
				<i class="bi bi-bar-chart-steps" aria-hidden="true"></i>
				<span class="sf-feature__title">{translate key="plugins.themes.saffron.feature.guidelines"}</span>
			</a>
		</section>
	{/if}

	{* Publication procedure *}
	{if $saffron.show.procedure}
		<section class="sf-procedure">
			<header class="sf-section-head">
				<h2 class="sf-section-title">{translate key="plugins.themes.saffron.procedure.title"}</h2>
				<p class="sf-section-sub">{translate key="plugins.themes.saffron.procedure.subtitle"}</p>
			</header>
			<ol class="sf-steps">
				<li class="sf-step">
					<h3>{translate key="plugins.themes.saffron.step1.title"}</h3>
					<p>{translate key="plugins.themes.saffron.step1.text"}</p>
					<a href="{$sfSubmitUrl}">{translate key="plugins.themes.saffron.submitPaper"}</a>
				</li>
				<li class="sf-step">
					<h3>{translate key="plugins.themes.saffron.step2.title"}</h3>
					<p>{translate key="plugins.themes.saffron.step2.text"}</p>
					<a href="{url page="about"}">{translate key="plugins.themes.saffron.readMore"}</a>
				</li>
				<li class="sf-step">
					<h3>{translate key="plugins.themes.saffron.step3.title"}</h3>
					<p>{translate key="plugins.themes.saffron.step3.text"}</p>
					<a href="{url page="login"}">{translate key="plugins.themes.saffron.step3.link"}</a>
				</li>
				<li class="sf-step">
					<h3>{translate key="plugins.themes.saffron.step4.title"}</h3>
					<p>{translate key="plugins.themes.saffron.step4.text"}</p>
					<a href="{url page="issue" op="archive"}">{translate key="plugins.themes.saffron.link.archives"}</a>
				</li>
			</ol>
		</section>
	{/if}

	{* Additional homepage content *}
	{if $additionalHomeContent}
		<div class="additional_content sf-additional">
			{$additionalHomeContent}
		</div>
	{/if}
</div><!-- .page -->

{include file="frontend/components/footer.tpl"}
