<script>
  let {checked = $bindable(), indeterminate = $bindable(), ...rest} = $props();
</script>

<input {...rest} type="checkbox" checkbox bind:checked bind:indeterminate />
