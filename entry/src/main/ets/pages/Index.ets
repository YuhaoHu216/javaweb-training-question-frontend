import { router } from '@kit.ArkUI';

interface GeneratedTypeLiteralInterface_1 {
  message?: string;
}

@Entry
@Component
struct Index {
  @State message: string = 'Hello World';

  aboutToAppear() {
    const params = router.getParams() as GeneratedTypeLiteralInterface_1;
    if (params && params.message) {
      this.message = params.message;
    }
  }

  build() {
    RelativeContainer() {
      Text(this.message)
        .id('HelloWorld')
        .fontSize(50)
        .fontWeight(FontWeight.Bold)
        .alignRules({
          center: { anchor: '__container__', align: VerticalAlign.Center },
          middle: { anchor: '__container__', align: HorizontalAlign.Center }
        })

      Button('跳转到登录页面')
        .id('LoginButton')
        .width(200)
        .height(50)
        .backgroundColor(0x4CAF50)
        .alignRules({
          top: { anchor: 'HelloWorld', align: VerticalAlign.Bottom },

        })
        .onClick(() => {
          router.pushUrl({ url: 'pages/Login' });
        })
    }
    .height('100%')
    .width('100%')
  }
}