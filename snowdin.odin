package snowdin

import "core:c"
import "core:fmt"
import "core:math/rand"
import "core:time"
import "vendor:raylib"

DO_DEBUG_WIND::#config(DEBUG_WIND,false)
DO_DEBUG_TIME::#config(DEBUG_TIME,false)

main::proc(){
   raylib.SetConfigFlags({
      .WINDOW_UNDECORATED,
      .WINDOW_UNFOCUSED,
      .WINDOW_TOPMOST,
      .WINDOW_TRANSPARENT,
      .WINDOW_MOUSE_PASSTHROUGH,
      .BORDERLESS_WINDOWED_MODE
   })
   raylib.InitWindow(1,1,"Snowdin")
   defer raylib.CloseWindow()
   monitor:=raylib.GetCurrentMonitor()
   width:=raylib.GetMonitorWidth(monitor)
   height:=raylib.GetMonitorHeight(monitor)
   hertz:=raylib.GetMonitorRefreshRate(monitor)
   raylib.SetWindowPosition(0,0)
   raylib.SetWindowSize(width,height+1)
   raylib.SetTargetFPS(60)
   image:=raylib.GenImageColor(width,height,raylib.BLANK)
   defer raylib.UnloadImage(image)
   for y in 0..<height{
      for _ in 0..<width/100{
         x:=c.int(rand.int32_range(0,width))
         raylib.ImageDrawPixel(&image,x,y,raylib.WHITE)
      }
   }
   texture:=raylib.LoadTextureFromImage(image)
   defer raylib.UnloadTexture(texture)
   _wind:c.int=0
   first:=true
   for !raylib.WindowShouldClose(){
      when DO_DEBUG_TIME{
         start:=time.tick_now()
         defer fmt.println(raylib.GetFrameTime()*1000,time.tick_since(start))
      }
      _wind+=rand.int32_range(-3,4)
      if _wind<-30{
         _wind+=1
      }else if _wind>30{
         _wind-=1
      }
      wind:=(_wind+5)/10
      when DO_DEBUG_WIND{
         fmt.println(_wind,wind)
      }
      for y:=height-1;y>=1;y-=1{
         for x:=width-1;x>=0;x-=1{
            raylib.ImageDrawPixel(&image,x,y,raylib.GetImageColor(image,(x-wind)%%width,y-1))
         }
      }
      for x in 0..<width{
         raylib.ImageDrawPixel(&image,x,0,raylib.BLANK)
      }
      for _ in 0..<width/100{
         x:=c.int(rand.int32_range(0,width))
         raylib.ImageDrawPixel(&image,x,0,raylib.WHITE)
      }
      raylib.UpdateTexture(texture,image.data)
      raylib.BeginDrawing()
      raylib.ClearBackground(raylib.BLANK)
      raylib.DrawTexture(texture,0,0,raylib.WHITE)
      raylib.EndDrawing()
   }
}
