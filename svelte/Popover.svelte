<script>
  import {mountPopover} from '../answerui/assets/floating.js';
  import {mountHoverPopover} from '../answerui/assets/interactions.js';

  const generatedId = $props.id();
  let {open = $bindable(false), trigger, children, side = 'bottom', align = 'start', sideOffset = 6, id = generatedId,
    hover = false, onOpenChange, class: className, ...rest} = $props();
  const triggerId = $derived(`${id}-trigger`);
  let popup = $state();
  const close = () => popup?.hidePopover();
  $effect(() => {
    const anchor = popup?.ownerDocument.getElementById(triggerId);
    if (anchor) return mountPopover(anchor, popup, {side, align, sideOffset, onOpenChange: next => {
      open = next;
      onOpenChange?.(next);
    }});
  });
  $effect(() => {
    const anchor = popup?.ownerDocument.getElementById(triggerId);
    if (hover && anchor) return mountHoverPopover(anchor, popup);
  });
  $effect(() => {
    if (popup && popup.matches(':popover-open') !== open) {
      if (open) popup.showPopover({source: popup.ownerDocument.getElementById(triggerId)});
      else close();
    }
  });
</script>

{@render trigger({id: triggerId, popovertarget: hover ? undefined : id, 'aria-controls': id, 'aria-expanded': open})}
<div {...rest} {id} bind:this={popup} class={className} popover="auto" popup>
  {@render children?.({ close })}
</div>
