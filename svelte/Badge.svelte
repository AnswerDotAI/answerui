<script>
  let {tone, variant, class: className, children, ...rest} = $props();
</script>

<span {...rest} badge class={className} ui-tone={tone} badge-variant={variant}>
  {@render children?.()}
</span>
