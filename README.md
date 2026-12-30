# NickoScope for Apple TV: the collection of screens

The 4K screens of the NickoScope app for Apple TV, one file a screen. The app carries the screens it was built with and
takes from here the ones that are new or changed, so a screen can be added or mended without building the app again.

4K-экраны приложения NickoScope для Apple TV, по одному файлу на экран. Приложение несёт в себе экраны, с которыми
собрано, и берёт отсюда новые и изменённые: экран можно добавить или поправить без пересборки приложения.

## A screen's file

`<id>.metal`: a few lines of tags, then one function in Metal's shading language.

```
// @id tourbillon
// @name.en Tourbillon
// @name.ru Турбийон
// @clock none            (or: corner - the small time in the corner)
static float3 scene(float2 p, float2 uv, U u, texture2d<float> font) { ... }
```

`p` is the point, centred, y up, the screen 2 units high; `u` carries the time of day, the calendar and the seconds
the screen has been on; `font` is the app's sheet of letters and digits. The function returns the colour of the point.

`index.json` lists the files with a check sum each; a file that does not match its sum is not used. Screens named in
`removed` are taken out of the app.

The files are written by the app's own tool (`nickoshot export`), not by hand.
