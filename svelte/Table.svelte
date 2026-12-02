<script>
  let {class: className, frameClass, label = 'Scrollable table', children, ...rest} = $props();
</script>

<!-- svelte-ignore a11y_no_noninteractive_tabindex (The overflow region must be keyboard-scrollable.) -->
<div table-frame class={frameClass} role="region" aria-label={label} tabindex="0">
  <table {...rest} table class={className}>{@render children?.()}</table>
</div>
