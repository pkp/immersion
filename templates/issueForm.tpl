{**
 * templates/controllers/grid/issues/form/issueData.tpl
 *
 * Copyright (c) 2014-2020 Simon Fraser University
 * Copyright (c) 2003-2020 John Willinsky
 * Distributed under the GNU GPL v3. For full terms see the file docs/COPYING.
 *
 * Form for creation and modification of an issue
 *}

{if !empty($sections)}
	{fbvFormArea id="sectionArea" title="editor.issues.sectionArea"}
		{fbvFormSection description="plugins.themes.immersion.colorPickInstructions" list=true}
			{foreach from=$sections item=section}
				{assign var=sectionId value=$section->getId()}
				{assign var=sectionColor value=$immersionSectionColor[$sectionId]|default:''}
				{* A color input can't be empty, so a checkbox sets whether the section has a background color *}
				<li class="immersionSectionColor" style="display: flex; align-items: center; gap: 0.5rem;">
					<label>
						<input
								id="immersionSectionColorEnabled-{$sectionId}"
								type="checkbox"
								class="field checkbox"
								name="immersionSectionColorEnabled[{$sectionId}]"
								value="1"{if $sectionColor} checked="checked"{/if}
						/>
						{$section->getLocalizedTitle()|escape}
					</label>
					<input
							id="immersionSectionColor-{$sectionId}"
							type="color"
							name="immersionSectionColor[{$sectionId}]"
							value="{$sectionColor|default:'#ffffff'|escape}"
							aria-label="{translate key="plugins.themes.immersion.colorPick"}: {$section->getLocalizedTitle()|escape}"
					/>
				</li>
			{/foreach}
		{/fbvFormSection}
	{/fbvFormArea}
{/if}

