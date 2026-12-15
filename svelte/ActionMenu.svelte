<script>
  import {Menu} from '@lucide/svelte';
  import DropdownMenu from './DropdownMenu.svelte';
  import IconButton from './IconButton.svelte';
  import MenuItem from './MenuItem.svelte';
  import MenuChoices from './MenuChoices.svelte';
  let {actions, onaction, label, icon: Icon = Menu, variant = 'secondary', open = $bindable(false), onOpenChange, children, ...rest} = $props();
</script>

<DropdownMenu align="end" bind:open {onOpenChange}>
  {#snippet trigger(props)}
    <IconButton {...props} {...rest} {label} title={label} {variant} size="sm"><Icon class="ui-icon" aria-hidden="true" /></IconButton>
  {/snippet}
  {@render children?.()}
  {#each actions as action, i}
    {@const ActionIcon = action.icon}
    {#if i && action.group !== actions[i - 1].group}<hr />{/if}
    {#if action.choices && action.inline}
      <div menu-inline={action.inline} aria-disabled={action.disabled || undefined}>
        <div menu-inline-label>{#if ActionIcon}<ActionIcon class="ui-icon" aria-hidden="true" />{/if}<span>{action.label}</span></div>
        <MenuChoices choices={action.choices} inline={action.inline} disabled={action.disabled} label={action.label}
          onselect={value => onaction(action.id, value)} />
      </div>
    {:else if action.choices}
      <details option-group inert={action.disabled}>
        <summary aria-disabled={action.disabled || undefined}>{#if ActionIcon}<ActionIcon class="ui-icon" aria-hidden="true" />{/if}<span>{action.label}</span></summary>
        {#if !action.disabled}
        <MenuChoices choices={action.choices} onselect={value => onaction(action.id, value)} />
        {/if}
      </details>
    {:else}
      <MenuItem disabled={action.disabled} checked={action.pressed} tone={action.tone} onSelect={() => onaction(action.id)}>
        {#if ActionIcon && action.pressed === undefined}<ActionIcon class="ui-icon" aria-hidden="true" />{/if}<span>{action.label}</span>
        {#if action.shortcut}<kbd toolbar-shortcut>{action.shortcut}</kbd>{/if}
      </MenuItem>
    {/if}
  {/each}
</DropdownMenu>
