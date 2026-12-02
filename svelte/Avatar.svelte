<script>
  let {name, src, size, onerror, class: className, ...rest} = $props();
  let failedSrc = $state();
  const initials = $derived((name?.trim().split(/\s+/).filter(Boolean) || [])
    .filter((_, i, names) => i === 0 || i === names.length - 1).map(part => part[0]).join('').toUpperCase() || '?');
</script>

{#if src && src !== failedSrc}
  <img {...rest} avatar class={className} {src} alt={name || 'Unknown'} style:--avatar-size={size}
    onerror={event => { failedSrc = src; onerror?.(event); }} />
{:else}
  <span {...rest} avatar class={className} role="img" aria-label={name || 'Unknown'} style:--avatar-size={size}>{initials}</span>
{/if}
