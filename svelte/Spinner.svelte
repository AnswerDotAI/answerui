<script>
  let {label = 'Loading…', class: className, children, ...rest} = $props();
</script>

<span {...rest} spinner class={className}>
  {#if children}{@render children()}{:else}{label}{/if}
</span>

