<script>
  let {trigger, children, side = 'top', sideOffset = 6, class: className, ...rest} = $props();
  const id = $props.id(), anchor = `--${id.replaceAll(':', '')}`;
  const opposite = {top: 'bottom', bottom: 'top', left: 'right', right: 'left'};
</script>

<span tooltip class={className}>
  {@render trigger({'aria-describedby': id, style: `anchor-name: ${anchor}`})}
  <span {...rest} {id} role="tooltip" style={`position-anchor: ${anchor}; position-area: ${side}; margin: 0; margin-${opposite[side]}: ${sideOffset}px`}>{@render children?.()}</span>
</span>
