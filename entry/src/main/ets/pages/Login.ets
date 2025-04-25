import http from '@ohos.net.http';
import router from '@ohos.router';
import { PromptAction } from '@kit.ArkUI';
import { BusinessError } from '@kit.BasicServicesKit';
import { ip } from '../config'; // 导入 ip 变量

interface LoginInfoData {
  userId: string;
  token: string;
}

interface LoginResponse {
  code: number;
  message?: string;
  data?: LoginInfoData;
}

interface LoginData {
  phone: string;
  password?: string;
  code?: string;
}

@Entry
@Component
struct Login {
  @State phone: string = ''; // 声明为响应式变量
  @State password: string = ''; // 声明为响应式变量
  @State code: string = ''; // 声明为响应式变量
  @State usePasswordLogin: boolean = true; // 控制登录模式切换，声明为响应式变量

  private uiContext: UIContext = this.getUIContext();
  private promptAction: PromptAction = this.uiContext.getPromptAction();

  build() {
    Column() {
      // 应用标题
      Text('智联优考')
        .fontSize(30)
        .fontWeight(FontWeight.Bold)
        .margin({ bottom: 30 })
        .alignSelf(ItemAlign.Center)

      // 手机号输入框
      TextInput({ placeholder: '请输入手机号' })
        .width('100%')
        .margin({ bottom: 15 })
        .onChange((value: string) => {
          this.phone = value;
        })

      // 密码登录或短信登录视图切换
      if (this.usePasswordLogin) {
        // 密码登录视图
        TextInput({ placeholder: '请输入密码' })
          .type(InputType.Password)
          .width('100%')
          .margin({ bottom: 15 })
          .onChange((value: string) => {
            this.password = value;
          })
      } else {
        // 短信登录视图
        Row(){
          TextInput({ placeholder: '请输入验证码' })
            .width('70%')
            .margin({ bottom: 15 })
            .onChange((value: string) => {
              this.code = value;
            })

          Button('获取验证码')
            .width('30%')
            .height(40)
            .margin({ bottom: 15 })
            .backgroundColor(0x2196F3)
            .fontColor(Color.White)
            .onClick(() => {
              this.sendSMS();
            })
        }

      }

      // 登录按钮
      Button(this.usePasswordLogin ? '密码登录' : '短信登录')
        .width('100%')
        .height(45)
        .margin({ bottom: 10 })
        .backgroundColor(0x4CAF50)
        .fontColor(Color.White)
        .borderRadius(12)
        .onClick(() => {
          this.login();
        })

      // 模式切换按钮
      Text(this.usePasswordLogin ? '切换为短信登录' : '切换为密码登录')
        .fontColor(0x666666)
        .fontSize(14)
        .alignSelf(ItemAlign.Center)
        .margin({ top: 10 })
        .onClick(() => {
          this.usePasswordLogin = !this.usePasswordLogin;
        })

      // 跳转到注册`界面的文本
      Text('还没账号？去注册')
        .fontColor(0x666666)
        .fontSize(14)
        .alignSelf(ItemAlign.Center)
        .margin({ top: 10 })
        .onClick(() => {
          router.pushUrl({ url: 'pages/Register' });
        })
    }
    .width('90%')
    .align(Alignment.Center)
    .backgroundColor(Color.White)
    .padding(20)
    .borderRadius(16)
  }

  // 登录方法（根据当前模式自动切换）
  async login() {
    const httpRequest = http.createHttp();
    let loginData: LoginData;

    // 根据 usePasswordLogin 的值选择不同的登录模型
    if (this.usePasswordLogin) {
      // 使用密码登录模型
      loginData = { phone: this.phone, password: this.password };
    } else {
      // 使用验证码登录模型
      loginData = { phone: this.phone, code: this.code };
    }

    const response = await httpRequest.request(
      ip + '/user/login',
      {
        method: http.RequestMethod.POST,
        header: {
          'Content-Type': 'application/json'
        },
        extraData: loginData,
      }
    );

    if (response.responseCode === 200) {
      const result: LoginResponse = JSON.parse(response.result as string);
      if (result.code === 0) {
        console.log('登录成功');
        router.pushUrl({ url: 'pages/Index' });
      } else {
        console.log('登录失败：' + (result.message || '未知错误'));
      }
      // 弹出提示框显示后端返回的 message
      try {
        this.promptAction.showToast({
          message: result.message || '登录成功',
          duration: 2000
        });
      } catch (error) {
        let message = (error as BusinessError).message;
        let code = (error as BusinessError).code;
        console.error(`showToast args error code is ${code}, message is ${message}`);
      }
    } else {
      console.log('请求失败');
      // 弹出提示框显示请求失败信息
      try {
        this.promptAction.showToast({
          message: '请求失败，请稍后重试',
          duration: 2000
        });
      } catch (error) {
        let message = (error as BusinessError).message;
        let code = (error as BusinessError).code;
        console.error(`showToast args error code is ${code}, message is ${message}`);
      }
    }
  }

  // 获取验证码方法（短信登录专用）
  async sendSMS() {
    const httpRequest = http.createHttp();
    const url = `${ip}/user/sendCode?phone=${this.phone}&type=login`;

    const response = await httpRequest.request(
      url,
      {
        method: http.RequestMethod.GET, // 修改为 GET 请求
        header: {
          'Content-Type': 'application/json'
        }
      }
    );

    if (response.responseCode === 200) {
      console.log('验证码已发送');
      // 弹出提示框显示后端返回的 message
      try {
        this.promptAction.showToast({
          message: '验证码已发送',
          duration: 2000
        });
      } catch (error) {
        let message = (error as BusinessError).message;
        let code = (error as BusinessError).code;
        console.error(`showToast args error code is ${code}, message is ${message}`);
      }
    } else {
      console.log('验证码发送失败');
      // 弹出提示框显示验证码发送失败信息
      try {
        this.promptAction.showToast({
          message: '验证码发送失败，请稍后重试',
          duration: 2000
        });
      } catch (error) {
        let message = (error as BusinessError).message;
        let code = (error as BusinessError).code;
        console.error(`showToast args error code is ${code}, message is ${message}`);
      }
    }
  }
}
