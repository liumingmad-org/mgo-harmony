import { Room } from "../tcp/TCPResponse";

@Component
export default struct BoardWidget {
  @Prop room: Room;

  build() {
    Text('go board')
  }
}