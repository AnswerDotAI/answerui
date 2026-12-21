<script>
  import IconButton from './IconButton.svelte';
  import {mountDialog} from '../answerui/assets/interactions.js';

  let {open = $bindable(false), ref = $bindable(), title, description = '', side = 'center', sheet = false,
    trigger, children, footer, onOpenChange, class: className, ...rest} = $props();
  const id = $props.id();
  function change(next) {
    if (next === open) return;
    open = next;
    onOpenChange?.(next);
  }
  const close = () => change(false);
  $effect(() => { if (ref) return mountDialog(ref); });
  $effect(() => {
    if (ref && open !== ref.open) {
      if (open) ref.showModal();
      else ref.close();
    }
  });
</script>

{@render trigger?.({ 'aria-haspopup': 'dialog', 'aria-controls': id, onclick: () => change(true) })}
<dialog {...rest} {id} bind:this={ref} dialog class={className} dialog-side={side} dialog-sheet={sheet || undefined}
  aria-labelledby={`${id}-title`}
  aria-describedby={description ? `${id}-description` : undefined} onclose={() => { if (!ref?.open) close(); }}>
  {#if open}
    <header>
      <h2 id={`${id}-title`}>{title}</h2>
      {#if description}<p id={`${id}-description`}>{description}</p>{/if}
    </header>
    <div>{@render children?.({ close })}</div>
    {#if footer}<footer>{@render footer({ close })}</footer>{/if}
    <IconButton dialog-close variant="quiet" label="Close dialog" onclick={close}>×</IconButton>
  {/if}
</dialog>
