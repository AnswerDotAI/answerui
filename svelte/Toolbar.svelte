<script>
  let {label, children, ref = $bindable(), ...rest} = $props();
</script>

<div {...rest} bind:this={ref} toolbar role="group" aria-label={label}>{@render children?.()}</div>
