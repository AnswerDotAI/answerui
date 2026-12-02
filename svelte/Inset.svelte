<script>
  let {as = 'div', gap, tone, class: className, children, ...rest} = $props();
</script>

<svelte:element this={as} {...rest} inset stack class={className} ui-tone={tone} style:--gap={gap}>
  {@render children?.()}
</svelte:element>
