<script>
  import MenuItem from './MenuItem.svelte';
  let {choices, onselect} = $props();
</script>

{#each choices as choice}
  <MenuItem href={choice.href} target={choice.target} download={choice.download} disabled={choice.disabled}
    checked={choice.pressed} onSelect={choice.href ? undefined : () => onselect(choice.value)}>
    <span>{choice.label}</span>{#if choice.shortcut}<kbd toolbar-shortcut>{choice.shortcut}</kbd>{/if}
  </MenuItem>
{/each}
