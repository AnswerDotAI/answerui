<script>
  import {getContext} from 'svelte';

  let {href, disabled = false, checked, tone, onSelect, children, class: className, ...rest} = $props();
  const id = getContext('answerui-dropdown');
</script>

{#if href}
  <a {...rest} menu-item href={disabled ? undefined : href} aria-disabled={disabled || undefined} class={className} ui-tone={tone}
    onclick={disabled ? undefined : onSelect}>{@render children?.()}</a>
{:else}
  <button {...rest} menu-item type="button" {disabled} aria-pressed={checked} class={className} ui-tone={tone}
    popovertarget={id} popovertargetaction="hide" onclick={onSelect}>{@render children?.()}</button>
{/if}
