<script>
  let {value, max = 100, tone, class: className, ...rest} = $props();
</script>

<progress {...rest} progress class={className} ui-tone={tone} {value} {max}></progress>

