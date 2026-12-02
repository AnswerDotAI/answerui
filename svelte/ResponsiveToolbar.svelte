<script>
  import {tick, untrack} from 'svelte';
  import {watchInlineFit} from '../answerui/assets/fit.js';
  import {mountToolbar} from '../answerui/assets/interactions.js';
  import Toolbar from './Toolbar.svelte';
  import IconButton from './IconButton.svelte';
  import DropdownMenu from './DropdownMenu.svelte';
  import MenuChoices from './MenuChoices.svelte';
  import ActionMenu from './ActionMenu.svelte';

  let {groups, onaction, label, ...rest} = $props();
  let host = $state(), wide = $state(null), narrow = $state(), compact = $state(false), menu = $state(null);
  $effect(() => {
    if (host && wide) return untrack(() => watchInlineFit(host, wide, fit));
  });
  $effect(() => { if (wide) return mountToolbar(wide); });
  function fit(next) {
    if (next === compact) return;
    const outgoing = compact ? narrow : wide, active = host.ownerDocument.activeElement;
    const group = menu?.group ?? (outgoing?.contains(active) ? active.closest('[data-action-group]')?.dataset.actionGroup : undefined);
    menu = null;
    compact = next;
    if (group != null) tick().then(() => {
      const row = compact ? narrow : wide;
      const target = row?.querySelector(`button[data-action-group="${group}"], [data-action-group="${group}"] button:not(:disabled)`);
      (target || row?.querySelector('button:not(:disabled)'))?.focus({preventScroll: true});
    });
  }
  function menuChanged(group, id, open) {
    if (open) menu = {group, id};
    else if (menu?.group === group && menu?.id === id) menu = null;
  }
</script>

{#snippet actionButton(props, action)}
  <IconButton {...props} label={action.label} title={action.shortcut ? `${action.label} · ${action.shortcut}` : action.label}
    variant="secondary" size="sm" tone={action.tone} aria-pressed={action.pressed}>
    <action.icon class="ui-icon" aria-hidden="true" />
  </IconButton>
{/snippet}

<Toolbar {...rest} bind:ref={host} {label} responsive-toolbar data-compact={compact ? '' : undefined}>
  <div bind:this={wide} toolbar-actions role="toolbar" aria-label={label} inert={compact}>
    {#each groups as group, gi (group.label)}
      <div toolbar-group data-action-group={gi} role="group" aria-label={groups.length > 1 ? group.label : undefined}>
        {#each group.actions as action, i (action.id)}
          {#if i && action.group !== group.actions[i - 1].group}<span toolbar-divider role="separator" aria-orientation="vertical"></span>{/if}
          {#if action.choices}
            <DropdownMenu align="end" open={menu?.group === gi && menu?.id === action.id}
              onOpenChange={open => menuChanged(gi, action.id, open)}>
              {#snippet trigger(menuProps)}
                {@render actionButton({...menuProps, disabled: action.disabled}, action)}
              {/snippet}
              <MenuChoices choices={action.choices} onselect={value => onaction(action.id, value)} />
            </DropdownMenu>
          {:else}
            {@render actionButton({disabled: action.disabled, onclick: () => onaction(action.id)}, action)}
          {/if}
        {/each}
      </div>
    {/each}
  </div>
  <div bind:this={narrow} toolbar-menu inert={!compact}>
    {#each groups as group, gi (group.label)}
      <ActionMenu label={group.label} icon={group.icon} actions={group.actions} data-action-group={gi}
        open={menu?.group === gi && menu?.id === null} onOpenChange={open => menuChanged(gi, null, open)} {onaction}/>
    {/each}
  </div>
</Toolbar>
