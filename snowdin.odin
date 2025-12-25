package snowdin

import "core:slice"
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
   pixels_width:=width/100
   pixels:=make([][2]c.int,pixels_width*height)
   for y in 0..<height{
      for i in 0..<pixels_width{
         x:=c.int(rand.int32_range(0,width))
         pixels[y*pixels_width+i]={x,y}
      }
   }
   _wind:c.int=0
   first:=true
   close:for{
      for row in 0..<height{
         row:=height-row-1
         if raylib.WindowShouldClose(){
            break close
         }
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
         for &pixel in pixels{
            pixel.x=(pixel.x+wind)%%width
            pixel.y+=1
         }
         for i in 0..<pixels_width{
            x:=c.int(rand.int32_range(0,width))
            pixels[row*pixels_width+i]={x,0}
         }
         raylib.BeginDrawing()
         raylib.ClearBackground(raylib.BLANK)
         for pixel in pixels{
            raylib.DrawPixel(pixel.x,pixel.y,raylib.WHITE)
         }
         raylib.EndDrawing()
      }
   }
}
