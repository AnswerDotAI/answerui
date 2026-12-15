<script>
  import {getContext} from 'svelte';
  import MenuItem from './MenuItem.svelte';
  let {choices, onselect, inline = '', disabled = false, label = ''} = $props();
  const id = getContext('answerui-dropdown');
</script>

{#if inline}
  <div menu-inline-choices={inline} role="group" aria-label={label || undefined}>
    {#each choices as choice}
      {@const off = disabled || choice.disabled}
      {#if choice.href}
        <a menu-inline-item href={off ? undefined : choice.href} target={choice.target} download={choice.download}
          aria-disabled={off || undefined} title={choice.title} aria-label={choice.ariaLabel}
          onclick={off ? undefined : () => { if (id) document.getElementById(id)?.hidePopover(); }}>{choice.label}</a>
      {:else}
        <button menu-inline-item type="button" disabled={off} aria-pressed={choice.pressed}
          title={choice.title} aria-label={choice.ariaLabel} popovertarget={id} popovertargetaction="hide"
          onclick={() => onselect?.(choice.value)}>{choice.label}</button>
      {/if}
    {/each}
  </div>
{:else}
  {#each choices as choice}
    <MenuItem href={choice.href} target={choice.target} download={choice.download} disabled={disabled || choice.disabled}
      checked={choice.pressed} onSelect={choice.href ? undefined : () => onselect(choice.value)}>
      <span>{choice.label}</span>{#if choice.shortcut}<kbd toolbar-shortcut>{choice.shortcut}</kbd>{/if}
    </MenuItem>
  {/each}
{/if}
