<script>
  let {children, ref = $bindable(), variant = 'primary', tone = 'accent', size = 'md', busy = false, type = 'button', ...rest} = $props();
</script>

<button {...rest} bind:this={ref} {type} btn btn-variant={variant} ui-tone={tone} btn-size={size}
  aria-busy={busy || rest['aria-busy']}>
  <span>{@render children?.()}</span>
</button>
