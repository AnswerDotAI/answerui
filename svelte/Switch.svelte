<script>
  let {checked = $bindable(), ...rest} = $props();
</script>

<input {...rest} type="checkbox" role="switch" switch bind:checked />
