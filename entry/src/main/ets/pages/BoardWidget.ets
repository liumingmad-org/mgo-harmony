import { Room } from "../tcp/TCPResponse";
import display from '@ohos.display';
import { BoardController } from "./RoomPage";
import Global from "../common/Global";

@Component
export default struct BoardWidget {
  @Link board: string[];
  @Link boardController: BoardController;

  private settings: RenderingContextSettings = new RenderingContextSettings(true);
  private canvasContext: CanvasRenderingContext2D = new CanvasRenderingContext2D(this.settings);
  private canvasSize: number = 0;

  aboutToAppear() {
    this.boardController.refresh = () => {
      this.refreshBoard();
    }

    let mydis: display.Display = display.getDefaultDisplaySync();
    this.canvasSize = Math.min(mydis.width, mydis.height) / mydis.densityPixels;
  }

  build() {
    Stack() {
      Image($r('app.media.wood'))
        .width('100%')
        .height('100%')
      Canvas(this.canvasContext)
        .width(this.canvasSize - 20)
        .height(this.canvasSize - 20)
        .onReady(() => {
          this.drawBoard(this.canvasContext, this.canvasContext.width);
        })
        .onClick((event) => {
          this.move(event.x, event.y);
        })
    }
    .alignContent(Alignment.Center)
    .width('100%')
    .height('100%')
  }

  move(ax: number, ay: number) {
    // 点击的位置转换成棋盘坐标
    let oneWidth = this.canvasContext.width / 18;
    let valx = ax % oneWidth;
    let x = Math.floor(ax / oneWidth) + (valx > oneWidth / 2 ? 1 : 0);
    let valy = ay % oneWidth;
    let y = Math.floor(ay / oneWidth) + (valy > oneWidth / 2 ? 1 : 0);
    console.log(`mgotest move(${x}, ${y})`)
    this.boardController.move(x, y);
  }

  refreshBoard() {
    this.canvasContext.clearRect(0, 0, this.canvasSize, this.canvasSize);
    this.drawBoard(this.canvasContext, this.canvasContext.width);
  }

  drawBoard(context: CanvasRenderingContext2D, size: number) {
    this.drawLine(context, size);
    this.drawStar(context, size);
    this.drawStone(context, size);
    this.drawFouce(context, size);
  }

  drawLine(context: CanvasRenderingContext2D, size: number) {
    context.lineWidth = 2.0;
    context.strokeRect(0, 0, size, size);

    context.lineWidth = 1.0;
    let subWidth: number = size / 18;

    for (let i = 1; i < 18; i++) {
      context.beginPath();
      let dx = i * subWidth;
      context.moveTo(dx, 0);
      context.lineTo(dx, size);
      context.stroke();
    }

    for (let i = 1; i < 18; i++) {
      context.beginPath();
      let dy = i * subWidth;
      context.moveTo(0, dy);
      context.lineTo(size, dy);
      context.stroke();
    }
  }

  drawStar(context: CanvasRenderingContext2D, size: number) {
    context.fillStyle = '#000000';

    let oneWidth: number = size / 18;
    let radius: number = oneWidth / 4;
    let x: number, y: number;

    x = oneWidth * 3;
    y = oneWidth * 3;
    this.drawArc(context, x, y, radius);

    x = oneWidth * 9;
    y = oneWidth * 3;
    this.drawArc(context, x, y, radius);

    x = oneWidth * 15;
    y = oneWidth * 3;
    this.drawArc(context, x, y, radius);

    x = oneWidth * 3;
    y = oneWidth * 9;
    this.drawArc(context, x, y, radius);

    x = oneWidth * 9;
    y = oneWidth * 9;
    this.drawArc(context, x, y, radius);

    x = oneWidth * 15;
    y = oneWidth * 9;
    this.drawArc(context, x, y, radius);

    x = oneWidth * 3;
    y = oneWidth * 15;
    this.drawArc(context, x, y, radius);

    x = oneWidth * 9;
    y = oneWidth * 15;
    this.drawArc(context, x, y, radius);

    x = oneWidth * 15;
    y = oneWidth * 15;
    this.drawArc(context, x, y, radius);
  }

  drawArc(context: CanvasRenderingContext2D, x: number, y: number, radius: number) {
    context.beginPath();
    context.arc(x, y, radius, 0, 2 * Math.PI);
    context.fill();
    context.closePath();
  }

  drawStone(context: CanvasRenderingContext2D, size: number) {
    let oneWidth: number = size / 18;
    let radius: number = oneWidth / 2;
    let boardSize = 19;
    let data = this.board;

    for (let i = 0; i < boardSize; i++) {
      for (let j = 0; j < boardSize; j++) {
        let one = data[j*boardSize+i];
        if (one == 'B') {
          context.fillStyle = Color.Black;
        } else if (one == 'W') {
          context.fillStyle = Color.White;
        } else {
          continue;
        }
        console.log(`mgotest drawStone(${i}, ${j})`);
        let x = oneWidth * i;
        let y = oneWidth * j;
        this.drawArc(context, x, y, radius);
      }
    }
  }

  drawFouce(context: CanvasRenderingContext2D, size: number) {}
}