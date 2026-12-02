<script>
  let {as = 'div', gap, class: className, children, ...rest} = $props();
</script>

<svelte:element this={as} {...rest} flow class={className} style:--flow-space={gap}>
  {@render children?.()}
</svelte:element>
