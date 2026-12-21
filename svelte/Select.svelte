<script>
  let {value = $bindable(), ref = $bindable(), chars, children, ...rest} = $props();
</script>

<select {...rest} bind:this={ref} select chars={chars != null || undefined} style:--ui-chars={chars} bind:value>{@render children?.()}</select>
