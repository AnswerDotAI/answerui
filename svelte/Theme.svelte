<script>
  let {mode = 'system', hue, tone, space, text, radius, relief, class: className, children, ...rest} = $props();
</script>

<div {...rest} ui class={className} ui-theme={mode === 'system' ? undefined : mode} ui-tone={tone}
  style:--hue={hue} style:--space={space} style:--text={text} style:--radius={radius} style:--relief={relief}>
  {@render children?.()}
</div>
