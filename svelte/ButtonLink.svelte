<script>
  let {children, variant = 'primary', tone = 'accent', size = 'md', ...rest} = $props();
</script>

<a {...rest} btn btn-variant={variant} ui-tone={tone} btn-size={size}>
  <span>{@render children?.()}</span>
</a>
