import http from '@ohos.net.http';
import router from '@ohos.router';
import { PromptAction } from '@kit.ArkUI';
import { BusinessError } from '@kit.BasicServicesKit';
import { ip } from '../config'; // 导入 ip 变量

interface RegisterData {
  phone: string;
  code: string;
  username: string;
  password: string;
}

interface RegisterResponse {
  code: number;
  message: string;
  data: string;
}

@Entry
@Component
struct Register {
  @State phone: string = ''; // 声明为响应式变量
  @State code: string = ''; // 声明为响应式变量
  @State username: string = ''; // 新增用户名输入框
  @State password: string = ''; // 新增密码输入框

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

      // 用户名输入框
      TextInput({ placeholder: '请输入用户名（可选）' })
        .width('100%')
        .margin({ bottom: 15 })
        .onChange((value: string) => {
          this.username = value;
        })

      // 密码输入框
      TextInput({ placeholder: '请输入密码（可选）' })
        .type(InputType.Password) // 设置为密码输入框
        .width('100%')
        .margin({ bottom: 15 })
        .onChange((value: string) => {
          this.password = value;
        })

      // 手机号输入框
      TextInput({ placeholder: '请输入手机号' })
        .width('100%')
        .margin({ bottom: 15 })
        .onChange((value: string) => {
          this.phone = value;
        })

      // 验证码输入框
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

      // 注册按钮
      Button('注册')
        .width('100%')
        .height(45)
        .margin({ bottom: 10 })
        .backgroundColor(0x4CAF50)
        .fontColor(Color.White)
        .borderRadius(12)
        .onClick(() => {
          this.register();
        })

      // 跳转到登录界面的文本
      Text('已有账号？去登录')
        .fontColor(0x666666)
        .fontSize(14)
        .alignSelf(ItemAlign.Center)
        .margin({ top: 10 })
        .onClick(() => {
          router.pushUrl({ url: 'pages/Login' });
        })
    }
    .width('90%')
    .align(Alignment.Center)
    .backgroundColor(Color.White)
    .padding(20)
    .borderRadius(16)
  }

  // 注册方法
  async register() {
    const httpRequest = http.createHttp();
    const registerData: RegisterData = { 
      phone: this.phone, 
      code: this.code,
      username: this.username, // 新增用户名字段
      password: this.password // 新增密码字段
    };

    const response = await httpRequest.request(
      ip + '/user/register',
      {
        method: http.RequestMethod.POST,
        header: {
          'Content-Type': 'application/json'
        },
        extraData: registerData,
      }
    );

    if (response.responseCode === 200) {
      const result: RegisterResponse = JSON.parse(response.result as string);
      if (result.code === 0) {
        console.log('注册成功');
        router.pushUrl({ url: 'pages/Login' });
      } else {
        console.log('注册失败：' + (result.message || '未知错误'));
      }
      // 弹出提示框显示后端返回的 message
      try {
        this.promptAction.showToast({
          message: result.message || '注册成功',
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

  // 获取验证码方法
  async sendSMS() {
    const httpRequest = http.createHttp();
    const url = `${ip}/user/sendCode?phone=${this.phone}&type=register`;

    const response = await httpRequest.request(
      url,
      {
        method: http.RequestMethod.GET,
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