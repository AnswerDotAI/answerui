<script>
  import IconButton from './IconButton.svelte';

  let {open = $bindable(false), title, description = '', side = 'center', dismissible,
    trigger, children, footer, onOpenChange, class: className, ...rest} = $props();
  const id = $props.id();
  let node = $state();
  function change(next) {
    if (next === open) return;
    open = next;
    onOpenChange?.(next);
  }
  const close = () => change(false);
  $effect(() => {
    if (node && open !== node.open) {
      if (open) node.showModal();
      else node.close();
    }
  });
</script>

{@render trigger?.({ 'aria-haspopup': 'dialog', 'aria-controls': id, onclick: () => change(true) })}
<dialog {...rest} {id} bind:this={node} dialog class={className} dialog-side={side}
  closedby={(dismissible ?? side !== 'center') ? 'any' : 'closerequest'} aria-labelledby={`${id}-title`}
  aria-describedby={description ? `${id}-description` : undefined} onclose={() => { if (!node.open) close(); }}>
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
