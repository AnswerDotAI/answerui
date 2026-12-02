<script>
  let {children, inset = false, ...rest} = $props();
</script>

<div {...rest} group group-variant={inset ? 'inset' : undefined}>{@render children?.()}</div>
