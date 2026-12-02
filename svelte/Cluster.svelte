<script>
  let {as = 'div', gap, wrap, justify, align, class: className, children, ...rest} = $props();
</script>

<svelte:element this={as} {...rest} cluster class={className} style:--gap={gap}
  style:--cluster-wrap={wrap === undefined ? undefined : wrap ? 'wrap' : 'nowrap'} style:--cluster-justify={justify} style:--cluster-align={align}>
  {@render children?.()}
</svelte:element>
