<script>
  let {value = $bindable(), chars, children, ...rest} = $props();
</script>

<select {...rest} select chars={chars != null || undefined} style:--ui-chars={chars} bind:value>{@render children?.()}</select>
