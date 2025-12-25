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
   pixels:=make([]bool,width*height)
   for y in 0..<height{
      for _ in 0..<width/100{
         x:=c.int(rand.int32_range(0,width))
         pixels[y*width+x]=true
      }
   }
   _wind:int=0
   first:=true
   for !raylib.WindowShouldClose(){
      when DO_DEBUG_TIME{
         start:=time.tick_now()
         defer fmt.println(raylib.GetFrameTime()*1000,time.tick_since(start))
      }
      _wind+=rand.int_range(-3,4)
      if _wind<-30{
         _wind+=1
      }else if _wind>30{
         _wind-=1
      }
      wind:=(_wind+5)/10
      when DO_DEBUG_WIND{
         fmt.println(_wind,wind)
      }
      copy(pixels[width:],pixels[:width*(height-1)])
      for y in 1..<height{
         slice.rotate_left(pixels[y*width:(y+1)*width],wind)
      }
      slice.fill(pixels[:width],false)
      for _ in 0..<width/100{
         x:=c.int(rand.int32_range(0,width))
         pixels[x]=true
      }
      raylib.BeginDrawing()
      raylib.ClearBackground(raylib.BLANK)
      for y in 0..<height{
         for x in 0..<width{
            if pixels[y*width+x]{
               raylib.DrawPixel(x,y,raylib.WHITE)
            }
         }
      }
      raylib.EndDrawing()
   }
}
