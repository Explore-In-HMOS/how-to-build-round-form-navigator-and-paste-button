import { pasteboard, BusinessError } from '@kit.BasicServicesKit';
import { promptAction, ArcScrollBar } from '@kit.ArkUI';

interface TaskStep {
  id: number;
  title: string;
  description: string;
  isCompleted: boolean;
  subTasks?: Task[];
}

interface Task {
  id: number;
  text: string;
}

@Entry
@Component
struct RoundTaskNavigator {
  @State currentStepIndex: number = 0;
  taskSteps: TaskStep[] = [
    {
      id: 1,
      title: 'Set Goal',
      description: 'Think about the main task you want to complete today.',
      isCompleted: false,
      subTasks: [
        { id: 1, text: 'Clarify goal' },
        { id: 2, text: 'Set priority level' },
        { id: 3, text: 'Estimate time' }
      ]
    },
    {
      id: 2,
      title: 'Calculate Route',
      description: 'What is the first step to achieve this goal?',
      isCompleted: false,
      subTasks: [
        { id: 1, text: 'List steps' },
        { id: 2, text: 'Identify resources' },
        { id: 3, text: 'Create timeline' }
      ]
    },
    {
      id: 3,
      title: 'Set Reminder',
      description: 'Set a time for this step and receive notifications.',
      isCompleted: false,
      subTasks: [
        { id: 1, text: 'Select time' },
        { id: 2, text: 'Set repeat interval' },
        { id: 3, text: 'Choose notification type' }
      ]
    },
    {
      id: 4,
      title: 'Complete Task',
      description: 'Great! You have completed all steps.',
      isCompleted: false,
      subTasks: [
        { id: 1, text: 'Final checks' },
        { id: 2, text: 'Press complete button' },
        { id: 3, text: 'Save results' }
      ]
    }
  ];
  private scroller: Scroller = new Scroller();
  private navPathStack: NavPathStack = new NavPathStack();
  @State private clipboardContent: string = '';

  private nextStep(): void {
    if (this.currentStepIndex < this.taskSteps.length - 1) {
      this.taskSteps[this.currentStepIndex].isCompleted = true;
      this.currentStepIndex++;
      this.scroller.scrollTo({ xOffset: 0, yOffset: 0 });
    } else {
      this.completeAllTasks();
    }
  }

  private prevStep(): void {
    if (this.currentStepIndex > 0) {
      this.currentStepIndex--;
      this.scroller.scrollTo({ xOffset: 0, yOffset: 0 });
    }
  }

  private completeAllTasks(): void {
    for (let i = 0; i < this.taskSteps.length; i++) {
      this.taskSteps[i].isCompleted = true;
    }
    promptAction.openToast({ message: '🎉 Great! Task completed.', duration: 1500 });
  }

  private handlePasteClick =
    (event: ClickEvent, result: PasteButtonOnClickResult, error?: BusinessError<void>): void => {
      if (result === PasteButtonOnClickResult.SUCCESS) {
        const systemPasteboard = pasteboard.getSystemPasteboard();
        systemPasteboard.getData((err: BusinessError, pasteData: pasteboard.PasteData) => {
          if (err) {
            console.error(`Paste error: ${err.code} - ${err.message}`);
            promptAction.openToast({ message: 'Cannot read clipboard', duration: 1000 });
            return;
          }
          const pastedText = pasteData.getPrimaryText();
          if (pastedText) {
            this.clipboardContent = pastedText;
            promptAction.openToast({ message: `Pasted: ${pastedText.substring(0, 20)}`, duration: 1500 });
          } else {
            promptAction.openToast({ message: 'No text in clipboard', duration: 1000 });
          }
        });
      } else {
        console.error(`PasteButton permission error: ${error?.code ?? 'Unknown'}`);
        promptAction.openToast({ message: 'Paste permission denied', duration: 1000 });
      }
    };

  @Builder
  SubTasksList(subTasks: Task[] | undefined) {
    if (subTasks && subTasks.length > 0) {
      Column({ space: 8 }) {
        Divider()
          .color('rgba(255,255,255,0.2)')
          .margin({ top: 12, bottom: 8 });

        Text('📋 To Do')
          .fontSize(12)
          .fontColor('rgba(255,255,255,0.6)')
          .alignSelf(ItemAlign.Start);

        ForEach(subTasks, (task: Task) => {
          Row({ space: 8 }) {
            Text(`${task.id}.`)
              .fontSize(13)
              .fontColor('#4A90E2');
            Text(task.text)
              .fontSize(13)
              .fontColor('rgba(255,255,255,0.8)')
              .layoutWeight(1);
          }
          .width('100%')
          .padding({
            left: 8,
            right: 8,
            top: 4,
            bottom: 4
          });
        }, (task: Task) => task.text);  // Fixed: use task.id as unique key
      }
      .width('100%');
    }
  }

  build() {
    Stack() {
      Scroll(this.scroller) {
        Column({ space: 12 }) {
          Text(this.taskSteps[this.currentStepIndex].title)
            .fontSize(22)
            .fontWeight(FontWeight.Bold)
            .fontColor(Color.White)
            .textAlign(TextAlign.Center)
            .margin({ top: 8 });

          Progress({
            value: ((this.currentStepIndex + 1) / this.taskSteps.length) * 100,
            total: 100,
            type: ProgressType.Ring
          })
            .width(88)
            .height(88)
            .color('#4A90E2')
            .backgroundColor('rgba(255,255,255,0.15)')
            .margin({ top: 8, bottom: 4 });

          Text(`Step ${this.currentStepIndex + 1} / ${this.taskSteps.length}`)
            .fontSize(12)
            .fontColor('#4A90E2')
            .fontWeight(FontWeight.Medium);

          Text(this.taskSteps[this.currentStepIndex].description)
            .fontSize(14)
            .fontColor('rgba(255,255,255,0.85)')
            .textAlign(TextAlign.Center)
            .lineHeight(20)
            .padding({ left: 12, right: 12, top: 8 });

          if (this.taskSteps[this.currentStepIndex].isCompleted) {
            Row({ space: 6 }) {
              Text('✅')
                .fontSize(14);
              Text('Completed')
                .fontSize(12)
                .fontColor('#4CAF50');
            }
            .margin({ top: 4 });
          }

          this.SubTasksList(this.taskSteps[this.currentStepIndex].subTasks);

          if (this.clipboardContent) {
            Column() {
              Text('📋 From clipboard')
                .fontSize(11)
                .fontColor('rgba(255,255,255,0.5)');
              Text(this.clipboardContent)
                .fontSize(12)
                .fontColor('rgba(255,255,255,0.7)')
                .padding(8)
                .backgroundColor('rgba(255,255,255,0.1)')
                .borderRadius(8)
                .margin({ top: 4 });
            }
            .width('100%')
            .padding({ top: 8 });
          }

          Column() {
            PasteButton({
              icon: PasteIconStyle.LINES,
              text: PasteDescription.PASTE,
              buttonType: ButtonType.Capsule
            })
              .padding({
                top: 6,
                bottom: 6,
                left: 12,
                right: 12
              })
              .onClick(this.handlePasteClick);
          }
          .margin({ top: 12, bottom: 8 })
          .alignItems(HorizontalAlign.Center);

          Row({ space: 40 }) {
            Button() {
              Image($r('sys.symbol.chevron_left'))
                .width(24)
                .height(24);
            }
            .type(ButtonType.Circle)
            .width(52)
            .height(52)
            .backgroundColor('rgba(255,255,255,0.15)')
            .onClick(() => this.prevStep())
            .enabled(this.currentStepIndex > 0)
            .opacity(this.currentStepIndex > 0 ? 1 : 0.4);

            Button(this.currentStepIndex === this.taskSteps.length - 1 ? '✓ Complete' : 'Next')
              .type(ButtonType.Capsule)
              .height(44)
              .padding({ left: 20, right: 20 })
              .backgroundColor('#4A90E2')
              .fontColor(Color.White)
              .fontSize(14)
              .fontWeight(FontWeight.Medium)
              .onClick(() => this.nextStep());
          }
          .margin({ top: 8, bottom: 24 });
        }
        .width('100%')
        .padding({
          left: 16,
          right: 16,
          top: 12,
          bottom: 20
        });
      }
      .scrollBar(BarState.Off)
      .scrollable(ScrollDirection.Vertical)
      .edgeEffect(EdgeEffect.Spring)
      .width('100%')
      .height('100%');

      ArcScrollBar({ scroller: this.scroller, state: BarState.Auto });
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#1A1A2E');
  }
}