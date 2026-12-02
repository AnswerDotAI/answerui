<script>
  let {as = 'div', size, class: className, children, ...rest} = $props();
</script>

<svelte:element this={as} {...rest} prose prose-size={size} class={className}>
  {@render children?.()}
</svelte:element>
