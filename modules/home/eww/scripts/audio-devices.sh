# Outputs and inputs, without unplugged ports
pw-dump | jq -c '
  def hidden($devs):
    .info.props as $p
    | [$devs[] | select(.id == $p["device.id"]) | .info.params.EnumRoute[]? | select(.devices | index($p["card.profile.device"]))]
    | length > 0 and all(.[]; .available == "no");
  def devices($nodes; $devs; $class; $default):
    [$nodes[] | select(.info.props["media.class"] == $class and (hidden($devs) | not))
     | {id, name: (.info.props["node.nick"] // .info.props["node.description"]), default: (.info.props["node.name"] == $default)}];
  (map(select(.type == "PipeWire:Interface:Metadata" and .props["metadata.name"] == "default"))[0].metadata // []) as $meta
  | map(select(.type == "PipeWire:Interface:Node")) as $nodes
  | map(select(.type == "PipeWire:Interface:Device")) as $devs
  | ($meta | map(select(.key == "default.audio.sink"))[0].value.name) as $sink
  | ($meta | map(select(.key == "default.audio.source"))[0].value.name) as $source
  | {outputs: devices($nodes; $devs; "Audio/Sink"; $sink), inputs: devices($nodes; $devs; "Audio/Source"; $source)}'
