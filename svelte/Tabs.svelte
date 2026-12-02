<script>
  import {mountTabs} from '../answerui/assets/interactions.js';

  let {items = [], value = $bindable(), panel, orientation = 'horizontal', activationMode = 'automatic',
    onValueChange, class: className, ...rest} = $props();
  const id = $props.id();
  let root = $state(), controller = $state.raw();
  $effect(() => {
    if (!root) return;
    const current = controller = mountTabs(root, {activationMode, onValueChange: next => { value = next; onValueChange?.(next); }});
    return current.dispose;
  });
  $effect(() => { items; if (controller) value = controller.setValue(value); });
</script>

<div {...rest} bind:this={root} tabs tabs-orientation={orientation} class={className}>
  <div tablist role="tablist" aria-orientation={orientation}>
    {#each items as item, i (item.value)}
      <button tab type="button" id={`${id}-tab-${i}`} role="tab" data-value={item.value} disabled={item.disabled}
        aria-controls={`${id}-panel-${i}`} aria-selected={item.value === (value ?? items.find(item => !item.disabled)?.value)}>{item.label}</button>
    {/each}
  </div>
  {#each items as item, i (item.value)}
    <div tabpanel id={`${id}-panel-${i}`} role="tabpanel" aria-labelledby={`${id}-tab-${i}`} tabindex="0"
      hidden={item.value !== (value ?? items.find(item => !item.disabled)?.value)}>{@render panel?.(item)}</div>
  {/each}
</div>
