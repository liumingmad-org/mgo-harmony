import Global from "../common/Global";
import { Node, Player, Room } from "../tcp/TCPResponse";

export class TimerText {
  private preTime: number; // unit: second
  private readSecondCount: number; // unit: 3次
  private moveTime: number; // unit: second

  constructor(preTime: number, readSecondCount: number, moveTime: number) {
    this.preTime = preTime;
    this.readSecondCount = readSecondCount;
    this.moveTime = moveTime
  }

  getMoveTimeText(): string {
    let minute: number = Math.floor(this.moveTime / 60);
    let second: number = this.moveTime % 60;
    let preSec = second < 10 ? '0' : '';
    return `${minute}:${preSec}${second}`;
  }

  getPreTimeText(): string {
    let minute = Math.floor(this.preTime / 60);
    let second = this.preTime % 60;
    let preSec = second < 10 ? '0' : '';
    return `${minute}:${preSec}${second}`;
  }

  getText(): string {
    if (this.readSecondCount == 0) {
      return this.getMoveTimeText();
    } else {
      return `${this.readSecondCount}次 ${this.getPreTimeText()}`;
    }
  }

  subOneSecond(): number {
    if (this.preTime > 0) {
      this.preTime--;
      return 0;
    }

    if (this.moveTime > 0) {
      this.moveTime--;
      return 0;
    }

    if (this.readSecondCount > 0) {
      this.readSecondCount--;
      this.moveTime = 59;
      return 0;
    }

    return 1;
  }
}

export class RoomProvider {
  private _room: Room;
  private _blackPlayer?: Player;
  private _whitePlayer?: Player;
  private _selfColor: string = 'X';
  private _blackTimeText: TimerText;
  private _whiteTimeText: TimerText;

  private _rootNode?: Node;
  private _currNode?: Node;

  private _maxDeep: number = 0;
  // 深度遍历，找到最深的节点，当作当前节点
  dfs(node: Node, depth: number): number {
    if (node.children.length == 0){
      return depth;
    }

    for (let child of node.children) {
      let d = this.dfs(child, depth + 1);
      if (d > this._maxDeep) {
        this._maxDeep = d;
        this._currNode = child;
      }
    }
    return this._maxDeep;
}

  constructor(room: Room) {
    this._room = room;

    // 遍历棋谱树，找到最深的节点，当作当前节点
    this._rootNode = this._room.board.tree;
    this._currNode = this._rootNode;
    this.dfs(this._rootNode, 0);

    for (const one of room.players!) {
      if (one.id == Global.myInfo.id.toString()) {
        this._selfColor = one.color;
        break;
      }
    }

    for (const player of room.players!) {
      if (player.color == 'B') {
        this._blackPlayer = player;
      } else if (player.color == 'W') {
        this._whitePlayer = player;
      }
    }

    this._blackTimeText = new TimerText(room.preTime!, room.readSecondCount!, room.moveTime!);
    this._whiteTimeText = new TimerText(room.preTime!, room.readSecondCount!, room.moveTime!);



}

  getBalckPlayer(): Player {
		return this._blackPlayer!;
	}

  getWhitePlayer(): Player {
    return this._whitePlayer!;
  }

  getBlackTime(): string {
    return this._blackTimeText.getText();
  }

  getWhiteTime(): string {
    return this._blackTimeText.getText();
  }

  getSelfColor(): string {
    return this._selfColor;
  }

  getCurrentNode(): Node {
    return this._currNode!;
  }

}