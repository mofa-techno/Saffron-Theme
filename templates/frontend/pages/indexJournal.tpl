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

{capture assign="sfSubmitUrl"}{url page="about" op="submissions"}{/capture}

<div class="page_index_journal sf-home">

	{call_hook name="Templates::Index::journal"}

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
			<a class="sf-feature" href="{url page="about" op="editorialTeam"}">
				<i class="bi bi-people" aria-hidden="true"></i>
				<span class="sf-feature__title">{translate key="plugins.themes.saffron.feature.editorial"}</span>
			</a>
			<a class="sf-feature" href="{url page="about" op="submissions" anchor="authorGuidelines"}">
				<i class="bi bi-bar-chart-steps" aria-hidden="true"></i>
				<span class="sf-feature__title">{translate key="plugins.themes.saffron.feature.guidelines"}</span>
			</a>
		</section>
	{/if}

	{* About the journal *}
	{if $saffron.show.about}
		<section class="sf-about" id="homepageAbout">
			<header class="sf-section-head">
				<h2 class="sf-section-title">{translate key="plugins.themes.saffron.aboutJournal"}</h2>
			</header>
			<div class="sf-about__grid{if !$homepageImage && !$currentContext->getLocalizedData('journalThumbnail')} sf-about__grid--text{/if}">
				{if $homepageImage}
					<div class="sf-about__media">
						<img src="{$publicFilesDir}/{$homepageImage.uploadName|escape:"url"}" alt="{$homepageImage.altText|escape|default:""}">
					</div>
				{elseif $currentContext->getLocalizedData('journalThumbnail')}
					{assign var="sfThumb" value=$currentContext->getLocalizedData('journalThumbnail')}
					<div class="sf-about__media">
						<img src="{$publicFilesDir}/{$sfThumb.uploadName|escape:"url"}" alt="{$sfThumb.altText|escape|default:""}">
					</div>
				{/if}
				<div class="sf-about__body">
					{if $currentContext->getLocalizedData('description')}
						<div class="sf-about__description">
							{$currentContext->getLocalizedData('description')}
						</div>
					{/if}
					{if $saffron.journalInfo}
						<h3 class="sf-about__subtitle">{translate key="plugins.themes.saffron.journalInformation"}</h3>
						<ul class="sf-info">
							{foreach from=$saffron.journalInfo item=row}
								<li>
									{if $row.label}<span class="sf-info__label">{$row.label|escape}</span>{/if}
									<span class="sf-info__value">{$row.value|escape}</span>
								</li>
							{/foreach}
						</ul>
					{/if}
					<a class="sf-link-more" href="{url page="about"}">{translate key="plugins.themes.saffron.readMore"} <i class="bi bi-arrow-right" aria-hidden="true"></i></a>
				</div>
			</div>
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
				<a class="sf-btn" href="{url page="about" op="submissions" anchor="authorGuidelines"}">{translate key="plugins.themes.saffron.link.guidelines"}</a>
				{if $saffron.cfpUrl}
					<a class="sf-btn" href="{$saffron.cfpUrl|escape}">{translate key="plugins.themes.saffron.readMore"}</a>
				{/if}
			</div>
		</section>
	{/if}

	{* Quick-link tiles *}
	{if $saffron.show.tiles}
		<nav class="sf-tiles" aria-label="{translate|escape key="plugins.themes.saffron.section.tiles"}">
			<a class="sf-tile" href="{$sfSubmitUrl}"><i class="bi bi-file-earmark-arrow-up sf-c-cyan" aria-hidden="true"></i><span>{translate key="plugins.themes.saffron.submitPaper"}</span></a>
			<a class="sf-tile" href="{url page="about" op="submissions" anchor="authorGuidelines"}"><i class="bi bi-journal-text sf-c-indigo" aria-hidden="true"></i><span>{translate key="plugins.themes.saffron.link.guidelines"}</span></a>
			<a class="sf-tile" href="{url page="issue" op="current"}"><i class="bi bi-journal-richtext sf-c-teal" aria-hidden="true"></i><span>{translate key="plugins.themes.saffron.link.currentIssue"}</span></a>
			<a class="sf-tile" href="{url page="issue" op="archive"}"><i class="bi bi-inboxes sf-c-red" aria-hidden="true"></i><span>{translate key="plugins.themes.saffron.link.archives"}</span></a>
			<a class="sf-tile" href="{url page="about" op="editorialTeam"}"><i class="bi bi-people sf-c-blue" aria-hidden="true"></i><span>{translate key="plugins.themes.saffron.link.editorialTeam"}</span></a>
			<a class="sf-tile" href="{url page="announcement"}"><i class="bi bi-megaphone sf-c-orange" aria-hidden="true"></i><span>{translate key="plugins.themes.saffron.link.announcements"}</span></a>
			<a class="sf-tile" href="{url page="search"}"><i class="bi bi-search sf-c-purple" aria-hidden="true"></i><span>{translate key="plugins.themes.saffron.search"}</span></a>
			<a class="sf-tile" href="{url page="about" op="contact"}"><i class="bi bi-envelope-paper sf-c-green" aria-hidden="true"></i><span>{translate key="plugins.themes.saffron.link.contact"}</span></a>
		</nav>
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
					<span class="sf-step__icon"><i class="bi bi-cloud-arrow-up-fill" aria-hidden="true"></i></span>
					<h3>{translate key="plugins.themes.saffron.step1.title"}</h3>
					<p>{translate key="plugins.themes.saffron.step1.text"}</p>
					<a href="{$sfSubmitUrl}">{translate key="plugins.themes.saffron.submitPaper"}</a>
				</li>
				<li class="sf-step">
					<span class="sf-step__icon"><i class="bi bi-card-checklist" aria-hidden="true"></i></span>
					<h3>{translate key="plugins.themes.saffron.step2.title"}</h3>
					<p>{translate key="plugins.themes.saffron.step2.text"}</p>
					<a href="{url page="about"}">{translate key="plugins.themes.saffron.readMore"}</a>
				</li>
				<li class="sf-step">
					<span class="sf-step__icon"><i class="bi bi-pencil-square" aria-hidden="true"></i></span>
					<h3>{translate key="plugins.themes.saffron.step3.title"}</h3>
					<p>{translate key="plugins.themes.saffron.step3.text"}</p>
					<a href="{url page="login"}">{translate key="plugins.themes.saffron.step3.link"}</a>
				</li>
				<li class="sf-step">
					<span class="sf-step__icon"><i class="bi bi-journal-check" aria-hidden="true"></i></span>
					<h3>{translate key="plugins.themes.saffron.step4.title"}</h3>
					<p>{translate key="plugins.themes.saffron.step4.text"}</p>
					<a href="{url page="issue" op="archive"}">{translate key="plugins.themes.saffron.link.archives"}</a>
				</li>
			</ol>
		</section>
	{/if}

	{* Announcements *}
	{if $saffron.show.announcements && $saffron.announcements}
		<section class="sf-announcements cmp_announcements" id="homepageAnnouncements">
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

	{* Current issue *}
	{if $saffron.show.issue && $issue}
		<section class="sf-issue current_issue" id="homepageIssue">
			<header class="sf-section-head">
				<h2 class="sf-section-title">{translate key="plugins.themes.saffron.link.currentIssue"}</h2>
				<p class="sf-section-sub current_issue_title">{$issue->getIssueIdentification()|strip_unsafe_html}</p>
			</header>
			{include file="frontend/objects/issue_toc.tpl" heading="h3"}
			<a href="{url page="issue" op="archive"}" class="sf-link-more read_more">
				{translate key="plugins.themes.saffron.viewAllIssues"} <i class="bi bi-arrow-right" aria-hidden="true"></i>
			</a>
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
