// TỰ SINH từ lib/data/exhibition.dart (nhánh develop) — đừng sửa tay.
// Thứ tự giống alphabeticalMarques(): bộ sưu tập mở A–Z, rồi Private A–Z.
// Kích thước ảnh là kích thước thật của file. Đường dẫn tương đối với gốc repo.
// Sinh lại: python3 backend/scripts/gen_seed.py > backend/db/seed-data.js

export const wings = [
  {
    "slug": "aston-martin",
    "name": "Aston Martin",
    "country": "United Kingdom",
    "tier": "supercar",
    "logo": "assets/logos/SuperCar/Aston Martin/aston-martin-logo-1987.png",
    "logoHasColour": true,
    "door": "assets/collections/aston_martin.jpg",
    "line": "Power, Beauty and Soul.",
    "grammar": "salon",
    "works": [
      {
        "model": "DB12",
        "year": 2023,
        "slug": "aston-martin-db12",
        "image": "assets/collections/cars/aston-martin-db12-1.jpg",
        "w": 1800,
        "h": 1012,
        "plate": "assets/collections/cars/aston-martin-db12-2.jpg",
        "note": null,
        "alt": "Aston Martin DB12"
      },
      {
        "model": "Vanquish",
        "year": 2024,
        "slug": "aston-martin-vanquish",
        "image": "assets/collections/cars/aston-martin-vanquish-1.jpg",
        "w": 1470,
        "h": 1800,
        "plate": "assets/collections/cars/aston-martin-vanquish-2.jpg",
        "note": null,
        "alt": "Aston Martin Vanquish"
      },
      {
        "model": "Vantage",
        "year": 2024,
        "slug": "aston-martin-vantage",
        "image": "assets/collections/cars/aston-martin-vantage-1.jpg",
        "w": 1800,
        "h": 1012,
        "plate": "assets/collections/cars/aston-martin-vantage-2.jpg",
        "note": null,
        "alt": "Aston Martin Vantage"
      },
      {
        "model": "One-77",
        "year": 2009,
        "slug": "aston-martin-one-77",
        "image": "assets/collections/cars/aston-martin-one-77-1.jpg",
        "w": 1800,
        "h": 1128,
        "plate": "assets/collections/cars/aston-martin-one-77-2.jpg",
        "note": "The most exclusive Aston Martin of the ‘Gaydon era’, One-77, was limited to 77 unique examples.",
        "alt": "Aston Martin One-77"
      }
    ]
  },
  {
    "slug": "bugatti",
    "name": "Bugatti",
    "country": "France",
    "tier": "hypercar",
    "logo": "assets/logos/HyperCar/Bugatti/bugatti-logo-2022.png",
    "logoHasColour": false,
    "door": "assets/collections/bugatti.jpg",
    "line": "If comparable, it is no longer Bugatti",
    "grammar": "salon",
    "works": [
      {
        "model": "Tourbillon",
        "year": 2024,
        "slug": "bugatti-tourbillon",
        "image": "assets/collections/cars/bugatti-tourbillon-1.jpg",
        "w": 1800,
        "h": 1106,
        "plate": "assets/collections/cars/bugatti-tourbillon-2.jpg",
        "note": null,
        "alt": "Bugatti Tourbillon"
      },
      {
        "model": "Chiron",
        "year": 2016,
        "slug": "bugatti-chiron",
        "image": "assets/collections/cars/bugatti-chiron-1.jpg",
        "w": 1800,
        "h": 1278,
        "plate": "assets/collections/cars/bugatti-chiron-2.jpg",
        "note": "Breaking new barriers and dimensions through a modern reinterpretation of BUGATTI'S iconic history.",
        "alt": "Bugatti Chiron"
      },
      {
        "model": "W16 Mistral",
        "year": 2022,
        "slug": "bugatti-w16-mistral",
        "image": "assets/collections/cars/bugatti-w16-mistral-1.jpg",
        "w": 1800,
        "h": 1200,
        "plate": "assets/collections/cars/bugatti-w16-mistral-2.jpg",
        "note": null,
        "alt": "Bugatti W16 Mistral"
      },
      {
        "model": "La Voiture Noire",
        "year": 2019,
        "slug": "bugatti-la-voiture-noire",
        "image": "assets/collections/cars/bugatti-la-voiture-noire-1.jpg",
        "w": 1800,
        "h": 1012,
        "plate": "assets/collections/cars/bugatti-la-voiture-noire-2.jpg",
        "note": "A one-of-a-kind homage to the long-lost Type 57 SC ATLANTIC.",
        "alt": "Bugatti La Voiture Noire"
      },
      {
        "model": "Centodieci",
        "year": 2022,
        "slug": "bugatti-centodieci",
        "image": "assets/collections/cars/bugatti-centodieci-1.jpg",
        "w": 1800,
        "h": 1200,
        "plate": "assets/collections/cars/bugatti-centodieci-2.jpg",
        "note": "Ten limited-edition tributes to the supercar of the 1990s—the EB 110.",
        "alt": "Bugatti Centodieci"
      }
    ]
  },
  {
    "slug": "ferrari",
    "name": "Ferrari",
    "country": "Italy",
    "tier": "supercar",
    "logo": "assets/logos/SuperCar/Ferrari/ferrari-logo-2002.png",
    "logoHasColour": true,
    "door": "assets/collections/ferrari-door.jpg",
    "line": "The best Ferrari ever made is the next one.",
    "grammar": "grid",
    "works": [
      {
        "model": "12Cilindri",
        "year": 2024,
        "slug": "ferrari-12cilindri",
        "image": "assets/collections/cars/ferrari-12cilindri-1.jpg",
        "w": 1800,
        "h": 1012,
        "plate": "assets/collections/cars/ferrari-12cilindri-2.jpg",
        "note": null,
        "alt": "Ferrari 12Cilindri"
      },
      {
        "model": "296 GTB",
        "year": 2022,
        "slug": "ferrari-296-gtb",
        "image": "assets/collections/cars/ferrari-296-gtb-1.jpg",
        "w": 1800,
        "h": 1012,
        "plate": "assets/collections/cars/ferrari-296-gtb-2.jpg",
        "note": null,
        "alt": "Ferrari 296 GTB"
      },
      {
        "model": "F8 Tributo",
        "year": 2019,
        "slug": "ferrari-f8-tributo",
        "image": "assets/collections/cars/ferrari-f8-tributo-1.jpg",
        "w": 1800,
        "h": 1012,
        "plate": "assets/collections/cars/ferrari-f8-tributo-2.jpg",
        "note": null,
        "alt": "Ferrari F8 Tributo"
      },
      {
        "model": "SF90 Stradale",
        "year": 2019,
        "slug": "ferrari-sf90-stradale",
        "image": "assets/collections/cars/ferrari-sf90-stradale-1.jpg",
        "w": 1800,
        "h": 1012,
        "plate": "assets/collections/cars/ferrari-sf90-stradale-2.jpg",
        "note": null,
        "alt": "Ferrari SF90 Stradale"
      }
    ]
  },
  {
    "slug": "gordon-murray",
    "name": "Gordon Murray Automotive",
    "country": "United Kingdom",
    "tier": "hypercar",
    "logo": "assets/logos/HyperCar/Gordon Murray Automotive/gma-logo-2017.png",
    "logoHasColour": true,
    "door": "assets/collections/gma.jpg",
    "line": "Driving Perfection",
    "grammar": "salon",
    "works": [
      {
        "model": "T.50",
        "year": 2020,
        "slug": "gma-t50",
        "image": "assets/collections/cars/gma-t50-1.jpg",
        "w": 1800,
        "h": 1162,
        "plate": "assets/collections/cars/gma-t50-2.jpg",
        "note": "A 663 bhp naturally aspirated V12 supercar with a revolutionary rear-mounted fan system. 997 kg. 100 units worldwide.",
        "alt": "Gordon Murray Automotive T.50"
      },
      {
        "model": "T.33",
        "year": 2022,
        "slug": "gma-t33",
        "image": "assets/collections/cars/gma-t33-1.jpg",
        "w": 1800,
        "h": 1200,
        "plate": "assets/collections/cars/gma-t33-2.jpg",
        "note": null,
        "alt": "Gordon Murray Automotive T.33"
      }
    ]
  },
  {
    "slug": "koenigsegg",
    "name": "Koenigsegg",
    "country": "Sweden",
    "tier": "hypercar",
    "logo": "assets/logos/HyperCar/Koenigsegg/koenigsegg-logo-2020.png",
    "logoHasColour": false,
    "door": "assets/collections/koenigsegg.jpg",
    "line": "No compromises. No fear of failure.",
    "grammar": "salon",
    "works": [
      {
        "model": "CC850",
        "year": 2022,
        "slug": "koenigsegg-cc850",
        "image": "assets/collections/cars/koenigsegg-cc850-1.jpg",
        "w": 1800,
        "h": 1312,
        "plate": "assets/collections/cars/koenigsegg-cc850-2.jpg",
        "note": null,
        "alt": "Koenigsegg CC850"
      },
      {
        "model": "Gemera",
        "year": 2023,
        "slug": "koenigsegg-gemera",
        "image": "assets/collections/cars/koenigsegg-gemera-1.jpg",
        "w": 1800,
        "h": 1312,
        "plate": "assets/collections/cars/koenigsegg-gemera-2.jpg",
        "note": null,
        "alt": "Koenigsegg Gemera"
      },
      {
        "model": "Jesko Attack",
        "year": 2021,
        "slug": "koenigsegg-jesko-attack",
        "image": "assets/collections/cars/koenigsegg-jesko-attack-1.jpg",
        "w": 1800,
        "h": 1312,
        "plate": "assets/collections/cars/koenigsegg-jesko-attack-2.jpg",
        "note": null,
        "alt": "Koenigsegg Jesko Attack"
      },
      {
        "model": "One:1",
        "year": 2014,
        "slug": "koenigsegg-one-1",
        "image": "assets/collections/cars/koenigsegg-one-1-1.jpg",
        "w": 1800,
        "h": 1312,
        "plate": "assets/collections/cars/koenigsegg-one-1-2.jpg",
        "note": null,
        "alt": "Koenigsegg One:1"
      },
      {
        "model": "CCXR Trevita",
        "year": 2009,
        "slug": "koenigsegg-ccxr-trevita",
        "image": "assets/collections/cars/koenigsegg-ccxr-trevita-1.jpg",
        "w": 1800,
        "h": 1312,
        "plate": "assets/collections/cars/koenigsegg-ccxr-trevita-2.jpg",
        "note": null,
        "alt": "Koenigsegg CCXR Trevita"
      }
    ]
  },
  {
    "slug": "lamborghini",
    "name": "Lamborghini",
    "country": "Italy",
    "tier": "supercar",
    "logo": "assets/logos/SuperCar/Lamborghini/lamborghini-logo-1998.png",
    "logoHasColour": true,
    "door": "assets/collections/lamborghini.jpg",
    "line": "Expect the Unexpected",
    "grammar": "wedge",
    "works": [
      {
        "model": "Revuelto",
        "year": 2023,
        "slug": "lamborghini-revuelto",
        "image": "assets/collections/cars/lamborghini-revuelto-1.jpg",
        "w": 1800,
        "h": 1029,
        "plate": "assets/collections/cars/lamborghini-revuelto-2.jpg",
        "note": null,
        "alt": "Lamborghini Revuelto"
      },
      {
        "model": "Temerario",
        "year": 2024,
        "slug": "lamborghini-temerario",
        "image": "assets/collections/cars/lamborghini-temerario-1.jpg",
        "w": 1800,
        "h": 1028,
        "plate": "assets/collections/cars/lamborghini-temerario-2.jpg",
        "note": null,
        "alt": "Lamborghini Temerario"
      },
      {
        "model": "Huracán STO",
        "year": 2021,
        "slug": "lamborghini-huracan-sto",
        "image": "assets/collections/cars/lamborghini-huracan-sto-1.jpg",
        "w": 1800,
        "h": 1029,
        "plate": "assets/collections/cars/lamborghini-huracan-sto-2.jpg",
        "note": null,
        "alt": "Lamborghini Huracán STO"
      },
      {
        "model": "Veneno",
        "year": 2013,
        "slug": "lamborghini-veneno",
        "image": "assets/collections/cars/lamborghini-veneno-1.jpg",
        "w": 1800,
        "h": 1012,
        "plate": "assets/collections/cars/lamborghini-veneno-2.jpg",
        "note": "The ultimate racing prototype for the road.",
        "alt": "Lamborghini Veneno"
      }
    ]
  },
  {
    "slug": "maserati",
    "name": "Maserati",
    "country": "Italy",
    "tier": "supercar",
    "logo": "assets/logos/SuperCar/Maserati/maserati-logo-2020.png",
    "logoHasColour": false,
    "door": "assets/collections/maserati.jpg",
    "line": "Luxury, Every Day",
    "grammar": "salon",
    "works": [
      {
        "model": "MC20",
        "year": 2020,
        "slug": "maserati-mc20",
        "image": "assets/collections/cars/maserati-mc20-1.jpg",
        "w": 1800,
        "h": 1013,
        "plate": "assets/collections/cars/maserati-mc20-2.jpg",
        "note": "Maserati MC20: the supercar interpreting the Trident's DNA through sportiness.",
        "alt": "Maserati MC20"
      },
      {
        "model": "GT2 Stradale",
        "year": 2024,
        "slug": "maserati-gt2-stradale",
        "image": "assets/collections/cars/maserati-gt2-stradale-1.jpg",
        "w": 1800,
        "h": 1013,
        "plate": "assets/collections/cars/maserati-gt2-stradale-2.jpg",
        "note": "Born on the track, built for the road.",
        "alt": "Maserati GT2 Stradale"
      },
      {
        "model": "MC12",
        "year": 2004,
        "slug": "maserati-mc12",
        "image": "assets/collections/cars/maserati-mc12-1.jpg",
        "w": 1800,
        "h": 1200,
        "plate": "assets/collections/cars/maserati-mc12-2.jpg",
        "note": null,
        "alt": "Maserati MC12"
      }
    ]
  },
  {
    "slug": "mclaren",
    "name": "McLaren",
    "country": "United Kingdom",
    "tier": "supercar",
    "logo": "assets/logos/SuperCar/McLaren/mclaren-logo-2018.png",
    "logoHasColour": false,
    "door": "assets/collections/mclaren.jpg",
    "line": "Fearlessly forward. The pursuit of better.",
    "grammar": "salon",
    "works": [
      {
        "model": "750S",
        "year": 2023,
        "slug": "mclaren-750s",
        "image": "assets/collections/cars/mclaren-750s-1.jpg",
        "w": 1800,
        "h": 984,
        "plate": "assets/collections/cars/mclaren-750s-2.jpg",
        "note": "Explore the McLaren 750S, with 750PS, a 4.0-litre twin-turbo V8, lightweight construction and an intensely connected driving experience.",
        "alt": "McLaren 750S"
      },
      {
        "model": "Artura",
        "year": 2022,
        "slug": "mclaren-artura",
        "image": "assets/collections/cars/mclaren-artura-1.jpg",
        "w": 1800,
        "h": 1043,
        "plate": "assets/collections/cars/mclaren-artura-2.jpg",
        "note": null,
        "alt": "McLaren Artura"
      },
      {
        "model": "765LT",
        "year": 2020,
        "slug": "mclaren-765lt",
        "image": "assets/collections/cars/mclaren-765lt-1.jpg",
        "w": 1800,
        "h": 1012,
        "plate": "assets/collections/cars/mclaren-765lt-2.jpg",
        "note": null,
        "alt": "McLaren 765LT"
      },
      {
        "model": "F1",
        "year": 1992,
        "slug": "mclaren-f1",
        "image": "assets/collections/cars/mclaren-f1-1.jpg",
        "w": 1800,
        "h": 1604,
        "plate": "assets/collections/cars/mclaren-f1-2.jpg",
        "note": "Discover the story of the legendary McLaren F1 - a technological masterpiece and the finest sports car of its generation.",
        "alt": "McLaren F1"
      }
    ]
  },
  {
    "slug": "pagani",
    "name": "Pagani",
    "country": "Italy",
    "tier": "hypercar",
    "logo": "assets/logos/HyperCar/Pagani/pagani-logo-2005.png",
    "logoHasColour": false,
    "door": "assets/collections/pagani.jpg",
    "line": "Knowledge is the daughter of experience",
    "grammar": "salon",
    "works": [
      {
        "model": "Utopia",
        "year": 2022,
        "slug": "pagani-utopia",
        "image": "assets/collections/cars/pagani-utopia-1.jpg",
        "w": 1800,
        "h": 1012,
        "plate": "assets/collections/cars/pagani-utopia-2.jpg",
        "note": null,
        "alt": "Pagani Utopia"
      },
      {
        "model": "Huayra R",
        "year": 2021,
        "slug": "pagani-huayra-r",
        "image": "assets/collections/cars/pagani-huayra-r-1.jpg",
        "w": 1800,
        "h": 1272,
        "plate": "assets/collections/cars/pagani-huayra-r-2.jpg",
        "note": null,
        "alt": "Pagani Huayra R"
      },
      {
        "model": "Zonda Cinque",
        "year": 2009,
        "slug": "pagani-zonda-cinque",
        "image": "assets/collections/cars/pagani-zonda-cinque-1.jpg",
        "w": 1800,
        "h": 1195,
        "plate": "assets/collections/cars/pagani-zonda-cinque-2.jpg",
        "note": null,
        "alt": "Pagani Zonda Cinque"
      },
      {
        "model": "Zonda HP Barchetta",
        "year": 2017,
        "slug": "pagani-zonda-hp-barchetta",
        "image": "assets/collections/cars/pagani-zonda-hp-barchetta-1.jpg",
        "w": 1800,
        "h": 1286,
        "plate": "assets/collections/cars/pagani-zonda-hp-barchetta-2.jpg",
        "note": null,
        "alt": "Pagani Zonda HP Barchetta"
      }
    ]
  },
  {
    "slug": "porsche",
    "name": "Porsche",
    "country": "Germany",
    "tier": "supercar",
    "logo": "assets/logos/SuperCar/Porsche/porsche-logo-2014.png",
    "logoHasColour": true,
    "door": "assets/collections/porsche.jpg",
    "line": "There is no substitute.",
    "grammar": "archive",
    "works": [
      {
        "model": "911 GT3 RS",
        "year": 2022,
        "slug": "porsche-911-gt3-rs",
        "image": "assets/collections/cars/porsche-911-gt3-rs-1.jpg",
        "w": 1800,
        "h": 1224,
        "plate": "assets/collections/cars/porsche-911-gt3-rs-2.jpg",
        "note": "The 911 GT3 RS in top form. With increased race track performance – thanks to radical downforce and intelligent lightweight construction.",
        "alt": "Porsche 911 GT3 RS"
      },
      {
        "model": "911 Turbo S",
        "year": 2020,
        "slug": "porsche-911-turbo-s",
        "image": "assets/collections/cars/porsche-911-turbo-s-1.jpg",
        "w": 1800,
        "h": 1013,
        "plate": "assets/collections/cars/porsche-911-turbo-s-2.jpg",
        "note": "One of a kind. Experience the perfect symbiosis of breathtaking performance and sporty elegance at the wheel of the new 911 Turbo S.",
        "alt": "Porsche 911 Turbo S"
      }
    ]
  },
  {
    "slug": "rimac",
    "name": "Rimac",
    "country": "Croatia",
    "tier": "hypercar",
    "logo": "assets/logos/HyperCar/Rimac/rimac-logo-2018.png",
    "logoHasColour": false,
    "door": "assets/collections/rimac.jpg",
    "line": "Forging the future, faster.",
    "grammar": "salon",
    "works": [
      {
        "model": "Nevera",
        "year": 2021,
        "slug": "rimac-nevera",
        "image": "assets/collections/cars/rimac-nevera-1.jpg",
        "w": 1800,
        "h": 986,
        "plate": "assets/collections/cars/rimac-nevera-2.jpg",
        "note": null,
        "alt": "Rimac Nevera"
      }
    ]
  },
  {
    "slug": "apollo",
    "name": "Apollo Automobil",
    "country": "Germany",
    "tier": "boutique",
    "logo": "assets/logos/Boutique/Apollo Automobil/apollo-logo-2016.png",
    "logoHasColour": true,
    "door": "assets/collections/apollo.jpg",
    "line": "Rebellious German Engineering",
    "grammar": "salon",
    "works": [
      {
        "model": "Intensa Emozione",
        "year": 2017,
        "slug": "apollo-ie",
        "image": "assets/collections/cars/apollo-ie-1.jpg",
        "w": 1800,
        "h": 1197,
        "plate": "assets/collections/cars/apollo-ie-2.jpg",
        "note": null,
        "alt": "Apollo Automobil Intensa Emozione"
      }
    ]
  },
  {
    "slug": "czinger",
    "name": "Czinger",
    "country": "United States",
    "tier": "boutique",
    "logo": "assets/logos/Boutique/Czinger/czinger-logo-2019.png",
    "logoHasColour": true,
    "door": "assets/collections/czinger.jpg",
    "line": "The archive for this marque is in preparation.",
    "grammar": "crest",
    "works": []
  },
  {
    "slug": "de-tomaso",
    "name": "De Tomaso",
    "country": "Italy",
    "tier": "boutique",
    "logo": "assets/logos/Boutique/De Tomaso/de-tomaso-logo-2022.png",
    "logoHasColour": true,
    "door": "assets/collections/detomaso.jpg",
    "line": "The archive for this marque is in preparation.",
    "grammar": "crest",
    "works": []
  },
  {
    "slug": "hennessey",
    "name": "Hennessey",
    "country": "United States",
    "tier": "boutique",
    "logo": "assets/logos/Boutique/Hennessey/hennessey-logo-2021.png",
    "logoHasColour": true,
    "door": "assets/collections/hennessey.jpg",
    "line": "The archive for this marque is in preparation.",
    "grammar": "crest",
    "works": []
  },
  {
    "slug": "pininfarina",
    "name": "Pininfarina",
    "country": "Italy",
    "tier": "boutique",
    "logo": "assets/logos/Boutique/Pininfarina/pininfarina-logo-2020.png",
    "logoHasColour": false,
    "door": "assets/collections/pininfarina.jpg",
    "line": "The archive for this marque is in preparation.",
    "grammar": "crest",
    "works": []
  },
  {
    "slug": "zenvo",
    "name": "Zenvo",
    "country": "Denmark",
    "tier": "boutique",
    "logo": "assets/logos/Boutique/Zenvo/zenvo-logo-2009.png",
    "logoHasColour": true,
    "door": "assets/collections/zenvo-door.jpg",
    "line": "The archive for this marque is in preparation.",
    "grammar": "crest",
    "works": []
  }
];

// Tài khoản demo. App chưa có màn đăng ký, nên tài khoản được tạo sẵn
// (thêm tài khoản khác bằng: npm run create-user).
export const collectors = [
  { email: 'alex@example.com', displayName: 'Alex Morgan', password: 'raveno2026', boutiqueAccess: false },
  { email: 'vip@example.com', displayName: 'Private Member', password: 'raveno2026', boutiqueAccess: true },
];
