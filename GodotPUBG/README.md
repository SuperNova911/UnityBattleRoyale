# Godot migration sidecar

এই project হলো Unity `UnityPUBG/`-এর পাশে তৈরি Godot 4.7 migration prototype। Unity project, scenes ও assets অক্ষত থাকবে; Godot parity যাচাই না হওয়া পর্যন্ত এটিকে replacement হিসেবে ব্যবহার করবেন না।

## বর্তমান playable slice

- Main menu থেকে offline arena চালু করা যায়; player name পরের scene-এ থাকে।
- WASD/arrow key দিয়ে হাঁটা যায়; mouse/touch tap দিয়ে aim করে fire করা যায়। Touch controls-এ movement pad ও attack button আছে।
- Player-এর health/shield damage ও training dummy-র damage HUD-এ দেখা যায়।
- Prototype-এর visual হলো Godot primitive blockout; Unity-এর model, terrain, animation, item database বা Photon networking এখনও port করা হয়নি।

## Parity কাজের ক্রম

1. **Core slice:** movement, aiming, projectile, health/shield, menu এবং touch input — এই sidecar-এ baseline।
2. **Items/loot:** Unity ScriptableObject data-কে Godot `Resource`-এ রূপান্তর; inventory stacks, backpack capacity, armor, consumables, spawn weights এবং loot buttons port ও test।
3. **World:** `Sandbox` বনাম disabled `GameWorld` কোনটি playable target তা যাচাই; terrain heightmap, spawn points, ring, camera/minimap, materials ও animations আলাদাভাবে পুনর্নির্মাণ।
4. **Online:** Photon Cloud-এর room matchmaking, relay, ownership ও scene sync Godot ENet-এ স্বয়ংক্রিয়ভাবে মেলে না। Production online port-এর আগে hosting/matchmaking backend নির্বাচন করতে হবে। এই prototype-এ online multiplayer নেই।
5. **Android/release:** Godot export templates ও Android SDK/keystore লাগবে; device-এ touch, safe areas, performance, asset loading এবং match parity পরীক্ষা ছাড়া release APK নয়।

## চালানো

Godot 4.7 দিয়ে `GodotPUBG/project.godot` খুলুন, অথবা repository root থেকে চালান:

```sh
godot --path GodotPUBG
```

এই migration branch-এ শুধু `GodotPUBG/` sidecar-এ কাজ করুন। Unity project-এর ফাইল মুছবেন বা সরাবেন না।