<script>
  import IconButton from './IconButton.svelte';

  let {
    duration = 5000, tone = 'neutral', title, children, ondismiss, dismissible = true,
    class: className, style, onanimationend, ...rest
  } = $props();
</script>

<div
  {...rest} toast class={className} ui-tone={tone}
  style={`${duration ? `--toast-duration: ${duration}ms;` : ''}${style ?? ''}`}
  onanimationend={event => { onanimationend?.(event); if (event.target === event.currentTarget) ondismiss?.(); }}
>
  <div>{#if title}<strong>{title}</strong>{/if}{@render children?.()}</div>
  {#if dismissible}<IconButton variant="quiet" label="Dismiss notification" onclick={ondismiss}>×</IconButton>{/if}
</div>
