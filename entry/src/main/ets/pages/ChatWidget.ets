import { Room } from "../tcp/TCPResponse";

@Component
export default struct ChatWidget {
  @Prop room: Room;

  build() {
    Text('chat widget')
  }
}