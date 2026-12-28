import { PhotosItemInterface } from "../viewmodel/PhotosItemInterface";
import { image } from "@kit.ImageKit";
import { ControllerPhotosInterface } from "../controller/ControllerPhotosInterface";

@Component
export struct ImageComponent {
  @State thumbnail: image.PixelMap | undefined = undefined;
  private requestId: number = 0;

  item: PhotosItemInterface = {} as PhotosItemInterface;
  controller?: ControllerPhotosInterface;

  aboutToAppear(): void {
    const requestId: number = ++this.requestId;
    // The timeline requests image thumbnails for both photos and videos.
    this.controller?.loadImage2Local(this.item.assetUrl).then(async (imageData: ArrayBuffer): Promise<void> => {
      if (requestId !== this.requestId) {
        return;
      }
      const imageSource: image.ImageSource = image.createImageSource(imageData);
      try {
        const options: image.DecodingOptions = {
          desiredPixelFormat: image.PixelMapFormat.RGBA_8888
        };
        const pixelMap: image.PixelMap = await imageSource.createPixelMap(options);
        if (requestId === this.requestId) {
          this.thumbnail = pixelMap;
        } else {
          await pixelMap.release();
        }
      } finally {
        await imageSource.release();
      }
    }).catch((error: Error) => {
      console.error("loadImage2Local error:", error);
    });
  }

  aboutToDisappear(): void {
    this.requestId++;
  }

  build() {
    Column() {
      Image(this.thumbnail).width('100%').height(100).backgroundColor(Color.Grey)
    }
  }
}
