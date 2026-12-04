extends "transaction-frames.gd"
var previous_nodes: Array=[]
func read_frame(tick: int) -> Dictionary:
    var ledger_state:=super.read_frame(tick)
    var nodes: Array=[]
    for p: CPUParticles2D in host.find_children("*","CPUParticles2D",true,false):
        if p.scene_file_path.is_empty(): continue
        nodes.append([str(p.get_path()),p.scene_file_path,p.is_visible_in_tree(),p.global_position.x,p.global_position.y,p.z_index])
    if nodes!=previous_nodes:
        print("PARTICLES_T ",tick," ",JSON.stringify(nodes))
        previous_nodes=nodes
    return ledger_state
