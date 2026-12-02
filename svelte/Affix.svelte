<script>
  let {as = 'span', class: className, children, ...rest} = $props();
</script>

<svelte:element this={as} {...rest} affix class={className}>{@render children?.()}</svelte:element>
