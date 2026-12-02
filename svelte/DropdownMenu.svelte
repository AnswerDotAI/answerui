<script>
  import {setContext} from 'svelte';
  import Popover from './Popover.svelte';

  let {open = $bindable(false), trigger, children, ...rest} = $props();
  const id = $props.id();
  setContext('answerui-dropdown', id);
</script>

<Popover {...rest} {id} dropdown bind:open {trigger}>
  {@render children?.()}
</Popover>
