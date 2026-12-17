import Foundation

/// Drawing language, 360 x 360 canvas, y grows downwards. Sections: "back", "fort", "life".
/// W wall with merlons   x y w h n      K plain shaded block  x y w h      V tapered tower  x y w h spread
/// C merlons only        x y w h n      T pointed roof        x y w h      J curved roof    x y w h
/// A arched opening      x y w h        S arrow loop          x y h        D masonry dashes x y w h count
/// R rectangle           x y w h        E ellipse             cx cy rx ry  P filled path    L stroked path (width first)
/// life: flag x y, glow x y w h, wave x y w, bird x y, smoke x y
struct Fort: Identifiable {
    let id, name, place, date, fact: String
    /// Area cut into stones: x, y, width, height.
    let cut: [Double]
    let art: String

    static let all: [Fort] = [mousa, rochester, khotyn, trakai, sanMarcos, krak, benhaddou, jinshanling, segovia, himeji]

    static let mousa = Fort(
        id: "mousa", name: "Broch of Mousa", place: "Shetland, Scotland", date: "About 100 BC",
        fact: "Built without mortar, it is the tallest broch still standing. A stair climbs between its two walls.",
        cut: [84, 84, 192, 224],
        art: """
        back
        R F4A259 0 0 360 360
        E FFE3A3 282 92 42 42
        P 2C7A8C M0 222 L360 222 L360 360 L0 360 Z
        P 1F5C70 M0 222 L96 222 Q60 206 0 204 Z
        P 6B8F3C M0 300 Q90 262 190 278 Q290 290 360 268 L360 360 L0 360 Z
        P 4F6F2E M0 338 Q170 300 360 330 L360 360 L0 360 Z
        fort
        V A89B84 130 96 100 206 32
        D 7E725F 132 108 96 84 20
        D 7E725F 120 196 120 96 30
        L C9BDA4 5 M130 98 L230 98
        A 2A2440 169 266 22 36
        R 7E725F 163 262 34 6
        A 2A2440 174 214 12 16
        A 2A2440 174 178 12 14
        life
        bird FFF6E0 60 80
        bird FFF6E0 110 52
        wave 8FD0D3 20 250 60
        wave 8FD0D3 280 244 50
        """)

    static let rochester = Fort(
        id: "rochester", name: "Rochester Castle", place: "Kent, England", date: "Keep begun about 1127",
        fact: "Three corner towers are square and one is round. The odd one was rebuilt after the siege of 1215.",
        cut: [60, 56, 240, 256],
        art: """
        back
        R 8CC5B8 0 0 360 360
        E E9F5DC 84 78 40 18
        E E9F5DC 112 68 28 18
        E E9F5DC 292 112 36 13
        P 4E9479 M0 250 Q110 214 220 244 Q300 260 360 232 L360 360 L0 360 Z
        P 2F6B5C M0 306 Q180 286 360 310 L360 360 L0 360 Z
        fort
        K D8C39A 92 104 176 204
        C D8C39A 112 94 136 11 6
        D B39A6D 120 120 120 176 34
        W E6D3AC 76 76 42 232 3
        D B39A6D 80 92 28 206 14
        W E6D3AC 242 76 42 232 3
        D B39A6D 246 92 28 206 14
        A 3A2C4A 138 138 14 26
        A 3A2C4A 173 138 14 26
        A 3A2C4A 208 138 14 26
        A 3A2C4A 138 196 14 24
        A 3A2C4A 173 196 14 24
        A 3A2C4A 208 196 14 24
        A 3A2C4A 168 264 26 44
        S 3A2C4A 95 128 18
        S 3A2C4A 95 196 18
        S 3A2C4A 261 128 18
        S 3A2C4A 261 196 18
        life
        flag C8342B 97 68
        flag C8342B 263 68
        bird 2F6B5C 190 46
        glow FFD36B 173 138 14 26
        """)

    static let khotyn = Fort(
        id: "khotyn", name: "Khotyn Fortress", place: "Chernivtsi region, Ukraine", date: "Stone walls from the 1200s",
        fact: "It guards a crossing of the Dniester. Dark red brick draws stepped patterns across its tall walls.",
        cut: [24, 48, 312, 256],
        art: """
        back
        R F7CF6B 0 0 360 360
        E FFF0BE 70 80 36 36
        P C98A3E M0 214 Q80 178 180 206 Q280 226 360 190 L360 360 L0 360 Z
        P 8C9A3A M0 290 Q180 266 360 284 L360 360 L0 360 Z
        P 3E7FA0 M0 330 Q180 312 360 326 L360 360 L0 360 Z
        fort
        K E2CDA6 70 158 220 144
        C E2CDA6 70 147 220 12 10
        L 9C3B2E 5 M78 232 L94 214 L110 232 L126 214 L142 232 L158 214 L174 232 L190 214 L206 232 L222 214 L238 232
        L 9C3B2E 5 M78 250 L94 232 L110 250 L126 232 L142 250 L158 232 L174 250 L190 232 L206 250 L222 232 L238 250
        K EAD9B6 36 136 52 166
        T 9C3B2E 28 74 68 64
        L 9C3B2E 4 M40 196 L50 184 L62 196 L74 184 L84 196
        S 2B2238 60 154 18
        S 2B2238 60 222 18
        K EAD9B6 136 112 56 190
        T 9C3B2E 126 56 76 58
        S 2B2238 152 130 18
        S 2B2238 172 130 18
        A 2B2238 150 262 28 40
        L 9C3B2E 4 M140 178 L150 166 L164 178 L178 166 L188 178
        K EAD9B6 262 128 60 174
        T 9C3B2E 252 62 80 68
        S 2B2238 280 146 18
        S 2B2238 300 146 18
        S 2B2238 290 222 18
        L 9C3B2E 4 M266 196 L278 184 L292 196 L306 184 L318 196
        life
        flag 2E5FA3 62 74
        flag 2E5FA3 292 62
        wave CFE6EA 60 342 70
        wave CFE6EA 230 338 70
        bird 6B4A2A 200 40
        """)

    static let trakai = Fort(
        id: "trakai", name: "Trakai Island Castle", place: "Lake Galve, Lithuania", date: "Finished in the early 1400s",
        fact: "The lake is its moat. Grand Duke Vytautas, who led Lithuania at its height, died here in 1430.",
        cut: [30, 44, 300, 240],
        art: """
        back
        R B9D9EC 0 0 360 360
        E FFFFFF 270 66 46 15
        E FFFFFF 300 56 28 15
        P 3F7A5A M0 238 Q60 214 120 230 Q240 246 360 220 L360 290 L0 290 Z
        P 2D6EA6 M0 278 L360 278 L360 360 L0 360 Z
        P 7C9B4B M24 286 Q180 268 336 286 Q300 298 180 298 Q60 298 24 286 Z
        fort
        K D2603E 148 92 64 190
        T 7A2B30 140 50 80 44
        D A8432C 152 106 42 160 16
        A 2B2238 158 120 10 24
        A 2B2238 176 120 10 24
        A 2B2238 194 120 10 24
        K C9563A 72 196 216 86
        C C9563A 72 186 216 11 11
        D A8432C 82 206 180 70 24
        K DE7049 40 160 46 122
        T 7A2B30 34 112 58 50
        K B9AFA0 40 250 46 32
        S 2B2238 60 178 18
        S 2B2238 60 214 18
        K DE7049 274 160 46 122
        T 7A2B30 268 112 58 50
        K B9AFA0 274 250 46 32
        S 2B2238 294 178 18
        S 2B2238 294 214 18
        A 2B2238 166 244 28 38
        K B9AFA0 86 266 80 16
        K B9AFA0 194 266 80 16
        life
        flag F2B632 180 52
        wave 9CC9E6 40 316 70
        wave 9CC9E6 210 328 90
        wave 9CC9E6 120 344 60
        glow FFD36B 158 120 10 24
        glow FFD36B 194 120 10 24
        """)

    static let sanMarcos = Fort(
        id: "sanmarcos", name: "Castillo de San Marcos", place: "Florida, United States", date: "1672 to 1695",
        fact: "Its walls are coquina, a soft stone made of shells. Cannonballs sank in instead of shattering it.",
        cut: [0, 112, 360, 184],
        art: """
        back
        R 5CC4C9 0 0 360 360
        E FFF4C7 76 72 34 34
        E E4F7F2 250 66 52 15
        E E4F7F2 286 54 30 16
        P 1D8793 M0 238 L360 238 L360 360 L0 360 Z
        P 8DB255 M0 290 Q180 270 360 290 L360 330 Q180 316 0 330 Z
        fort
        P D9C9AE M84 186 L276 186 L284 294 L76 294 Z
        C D9C9AE 92 176 176 11 8
        D B29C7B 100 204 160 80 26
        P EADCC2 M4 180 L92 180 L112 294 L0 294 Z
        P CDBB9C M70 180 L92 180 L112 294 L86 294 Z
        C EADCC2 10 170 78 11 4
        D B29C7B 10 196 58 88 14
        P EADCC2 M268 180 L356 180 L360 294 L248 294 Z
        P CDBB9C M268 180 L290 180 L276 294 L248 294 Z
        C EADCC2 272 170 78 11 4
        D B29C7B 294 196 58 88 14
        K F4E9D3 76 144 22 40
        E C8342B 87 144 14 11
        S 2B2238 86 156 12
        K F4E9D3 262 144 22 40
        E C8342B 273 144 14 11
        S 2B2238 272 156 12
        A 2B2238 164 244 32 50
        R B29C7B 158 240 44 6
        life
        flag C8342B 180 178
        wave BDEBE8 20 262 40
        wave BDEBE8 40 346 90
        wave BDEBE8 220 344 80
        bird FFFFFF 160 70
        """)

    static let krak = Fort(
        id: "krak", name: "Krak des Chevaliers", place: "Homs Governorate, Syria", date: "Mostly 1142 to 1271",
        fact: "One castle inside another. Archers on the high inner wall could shoot over the heads of those below.",
        cut: [12, 60, 336, 248],
        art: """
        back
        R E98B6D 0 0 360 360
        E FFD9A0 256 84 50 50
        P B2574F M0 236 Q70 186 150 216 Q250 246 360 196 L360 360 L0 360 Z
        P 7B3B4B M0 304 Q180 276 360 304 L360 360 L0 360 Z
        fort
        K EBCB98 96 124 168 104
        C EBCB98 96 113 168 12 8
        D C39A62 110 138 130 60 18
        W F3D9AC 76 88 46 140 3
        W F3D9AC 238 88 46 140 3
        W F3D9AC 152 100 52 128 4
        A 3B2440 170 124 16 26
        S 3B2440 98 112 18
        S 3B2440 260 112 18
        V E0B87E 106 176 34 62 14
        V E0B87E 220 176 34 62 14
        K DDB57C 30 226 300 78
        C DDB57C 30 215 300 12 14
        D B48850 44 240 270 54 34
        W EBCB98 18 204 48 100 3
        W EBCB98 106 210 42 94 3
        W EBCB98 212 210 42 94 3
        W EBCB98 294 204 48 100 3
        S 3B2440 40 226 18
        S 3B2440 126 230 18
        S 3B2440 232 230 18
        S 3B2440 317 226 18
        A 3B2440 166 258 28 46
        life
        flag FFF1D6 99 80
        flag FFF1D6 261 80
        bird 7B3B4B 60 60
        glow FFD36B 170 124 16 26
        """)

    static let benhaddou = Fort(
        id: "benhaddou", name: "Aït Benhaddou", place: "Ouarzazate, Morocco", date: "Present buildings from the 1600s on",
        fact: "A fortified village of packed earth. Rain wears the walls, so people must keep renewing them.",
        cut: [20, 60, 320, 250],
        art: """
        back
        R 57A6C7 0 0 360 360
        E FFF0C2 300 66 30 30
        P D99058 M0 208 Q70 120 180 108 Q280 116 360 206 L360 360 L0 360 Z
        P B5683A M0 300 Q180 280 360 302 L360 360 L0 360 Z
        P 3F8F8A M0 336 Q180 322 360 340 L360 360 L0 360 Z
        fort
        V C97B45 154 78 48 120 5
        C C97B45 154 68 48 11 3
        R 6B2F28 166 96 6 12
        R 6B2F28 184 96 6 12
        K D88C53 92 152 80 90
        C D88C53 92 143 80 10 5
        K CF8149 192 148 92 94
        C CF8149 192 139 92 10 5
        R 6B2F28 206 164 8 12
        R 6B2F28 228 164 8 12
        R 6B2F28 250 164 8 12
        R 6B2F28 106 168 8 12
        R 6B2F28 128 168 8 12
        V E39B60 32 180 50 126 6
        C E39B60 32 170 50 11 3
        V E39B60 268 188 50 118 6
        C E39B60 268 178 50 11 3
        K E6A36B 80 220 110 86
        C E6A36B 80 211 110 10 7
        K DB9158 186 228 86 78
        C DB9158 186 219 86 10 5
        L 8F4A2C 3 M40 206 L48 198 L56 206 L64 198 L72 206
        L 8F4A2C 3 M276 214 L284 206 L292 214 L300 206 L308 214
        R 6B2F28 52 222 8 14
        R 6B2F28 289 230 8 14
        R 6B2F28 96 238 8 12
        R 6B2F28 120 238 8 12
        R 6B2F28 162 238 8 12
        R 6B2F28 204 244 8 12
        R 6B2F28 240 244 8 12
        A 6B2F28 130 266 24 40
        A 6B2F28 218 274 18 32
        life
        smoke F4E3CC 128 140
        smoke F4E3CC 240 136
        bird FFFFFF 80 74
        wave A9DAD2 60 348 60
        glow FFD36B 206 164 8 12
        glow FFD36B 120 238 8 12
        """)

    static let jinshanling = Fort(
        id: "jinshanling", name: "Jinshanling", place: "Great Wall, Hebei, China", date: "Rebuilt from 1570",
        fact: "Watchtowers stand close together here, so a signal could be seen and passed along quickly.",
        cut: [0, 84, 360, 236],
        art: """
        back
        R D6E4B8 0 0 360 360
        E F7A93B 74 78 34 34
        P 9CBF8E M0 170 L60 120 L120 172 L190 104 L270 176 L320 132 L360 160 L360 360 L0 360 Z
        P 5F9A76 M0 236 L70 188 L150 232 L230 182 L300 226 L360 192 L360 360 L0 360 Z
        P 2F6B5C M0 316 L90 292 L190 312 L280 290 L360 312 L360 360 L0 360 Z
        fort
        P C4B59C M0 222 L120 190 L120 316 L0 316 Z
        P C4B59C M236 190 L360 240 L360 316 L236 316 Z
        L 9C8C72 4 M0 238 L120 206
        L 9C8C72 4 M236 206 L360 256
        P C4B59C M6 221 L6 209 L20 205 L20 217 Z
        P C4B59C M34 213 L34 201 L48 197 L48 209 Z
        P C4B59C M62 206 L62 194 L76 190 L76 202 Z
        P C4B59C M90 198 L90 186 L104 182 L104 194 Z
        P C4B59C M252 197 L252 185 L266 190 L266 203 Z
        P C4B59C M280 208 L280 196 L294 202 L294 214 Z
        P C4B59C M308 220 L308 208 L322 213 L322 226 Z
        P C4B59C M336 231 L336 219 L350 225 L350 237 Z
        D 9C8C72 8 250 100 56 18
        D 9C8C72 254 268 98 42 16
        V DCCFB6 120 158 120 158 8
        C DCCFB6 120 147 120 12 6
        L A89878 5 M119 178 L241 178
        D A89878 126 186 104 116 24
        A 33283C 138 206 18 30
        A 33283C 171 206 18 30
        A 33283C 204 206 18 30
        K E5DAC2 146 120 68 28
        A 33283C 174 128 12 20
        J 4B5A66 132 94 96 28
        life
        smoke FFFFFF 180 92
        flag F7A93B 132 146
        flag F7A93B 228 146
        bird 2F6B5C 250 60
        glow FFD36B 138 206 18 30
        glow FFD36B 204 206 18 30
        """)

    static let segovia = Fort(
        id: "segovia", name: "Alcázar of Segovia", place: "Segovia, Spain", date: "Recorded from the early 1100s",
        fact: "It stands on a crag where two rivers meet, and from below it looks like the bow of a stone ship.",
        cut: [40, 24, 280, 236],
        art: """
        back
        R F6C9C0 0 0 360 360
        E FFFFFF 70 92 40 14
        E FFFFFF 96 82 26 15
        P C9879A M0 250 Q90 200 190 230 Q280 250 360 214 L360 360 L0 360 Z
        P 8F6F78 M30 262 L330 262 L300 312 L262 360 L110 360 L64 310 Z
        P 755966 M190 262 L330 262 L300 312 L262 360 L214 360 Z
        P 4F7A4A M0 336 Q60 306 120 330 Q180 350 240 328 Q300 310 360 334 L360 360 L0 360 Z
        fort
        W EBD3A0 206 84 76 176 5
        D C4A567 212 100 50 140 18
        K EBD3A0 200 74 14 34
        T 3E4A78 196 48 22 28
        K EBD3A0 237 70 14 34
        T 3E4A78 233 44 22 28
        K EBD3A0 274 74 14 34
        T 3E4A78 270 48 22 28
        A 3A2440 222 130 12 22
        A 3A2440 246 130 12 22
        K E2C68E 92 168 130 92
        P 3E4A78 M86 170 L104 136 L214 136 L226 170 Z
        A 3A2440 128 188 12 20
        A 3A2440 154 188 12 20
        A 3A2440 180 188 12 20
        D C4A567 106 218 104 36 14
        K F3DFB2 60 148 42 112
        T 3E4A78 54 82 54 68
        S 3A2440 80 166 18
        S 3A2440 80 206 18
        K F3DFB2 108 128 24 60
        T 3E4A78 103 74 34 56
        S 3A2440 119 142 14
        K F3DFB2 278 182 36 78
        T 3E4A78 273 134 46 50
        S 3A2440 295 200 16
        life
        flag C8342B 81 84
        flag C8342B 244 46
        bird 8F6F78 170 52
        bird 8F6F78 146 70
        glow FFD36B 128 188 12 20
        glow FFD36B 180 188 12 20
        glow FFD36B 222 130 12 22
        """)

    static let himeji = Fort(
        id: "himeji", name: "Himeji Castle", place: "Hyogo, Japan", date: "Main keep finished in 1609",
        fact: "White plaster protects the wood from fire. The paths to the keep twist and double back to confuse attackers.",
        cut: [36, 28, 288, 284],
        art: """
        back
        R 9AB8E0 0 0 360 360
        E F3F0FF 64 104 46 14
        E F3F0FF 300 70 40 14
        P 7F95C4 M0 232 Q90 180 190 214 Q290 236 360 198 L360 360 L0 360 Z
        P 5E8A58 M0 304 Q180 286 360 304 L360 360 L0 360 Z
        E F5A9BC 24 296 40 28
        E F7BECB 54 310 34 22
        E F5A9BC 342 298 40 28
        E F7BECB 312 312 34 22
        fort
        V B7AC9A 74 244 212 66 24
        D 8F8472 72 254 210 50 30
        K FBFAF5 86 208 188 38
        J 47536B 64 180 232 32
        K FBFAF5 104 156 152 28
        J 47536B 84 130 192 30
        P FBFAF5 M150 158 L180 132 L210 158 Z
        L 47536B 5 M144 160 L180 130 L216 160
        K FBFAF5 124 106 112 28
        J 47536B 104 82 152 28
        K FBFAF5 144 62 72 24
        J 47536B 122 36 116 30
        P E0B23C M140 36 Q144 26 152 28 L148 38 Z
        P E0B23C M220 36 Q216 26 208 28 L212 38 Z
        R 33283C 104 222 10 14
        R 33283C 128 222 10 14
        R 33283C 152 222 10 14
        R 33283C 198 222 10 14
        R 33283C 222 222 10 14
        R 33283C 246 222 10 14
        R 33283C 118 166 9 11
        R 33283C 136 166 9 11
        R 33283C 216 166 9 11
        R 33283C 234 166 9 11
        R 33283C 144 114 9 12
        R 33283C 168 114 9 12
        R 33283C 192 114 9 12
        R 33283C 158 70 9 10
        R 33283C 192 70 9 10
        life
        bird FFFFFF 70 58
        bird FFFFFF 100 40
        glow FFD36B 128 222 10 14
        glow FFD36B 222 222 10 14
        glow FFD36B 168 114 9 12
        glow FFD36B 158 70 9 10
        """)
}
