<script>
  let {as = 'div', gap, class: className, children, ...rest} = $props();
</script>

<svelte:element this={as} {...rest} stack class={className} style:--gap={gap}>
  {@render children?.()}
</svelte:element>
