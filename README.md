# 3, 2, 1 *ahhh*

That's all it does.
I've tried to make something a bit more complex than a hello world in Assembly. So, I came up with this weird ass idea.
Why? Because why not!

## Building
Dependencies:
- `nasm`
- `ld`

Run the `build.sh` script:
```
$ ./build.sh
```

This build script will detect your main playback device (/dev/snd/). And it will update the variable in `pcm.asm`.\
Although, you can compile it by yourself by just using `nasm` and `ld`. Don't forget to make sure `dev_pcm db` in
`pcm.asm` points to the right sound device.\

You can get a list of PCM devices by running the following command:
```
$ cat /proc/asound/pcm
```

The output will look like something like this:
```
00-03: HDMI 0 : HDMI 0 : playback 1
01-02: ALC236 Analog : ALC236 Analog : playback 1 : capture 1
...
```

In this case, the active PCM device will be `ALC236 Analog`. First number in the line is Card (1), second number is Device (2).
So you'll modify `dev_pcm` in `pcm.asm` to equal to `/dev/snd/pcmC1D2p`

---
<p align="center">
    <img width="200" height="400" src="./img/blush.jpg">
</p>
