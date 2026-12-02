<script>
  let {as = 'div', gap, minWidth, class: className, children, ...rest} = $props();
</script>

<svelte:element this={as} {...rest} grid class={className} style:--gap={gap} style:--grid-min={minWidth}>
  {@render children?.()}
</svelte:element>
