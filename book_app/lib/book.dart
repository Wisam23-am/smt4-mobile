class Book {
  String name;
  String image;
  String description;
  double rating;
  int page;
  String language;
  String author;
  int year;
  String category;
  bool isFavorite;

  Book({
    required this.name,
    required this.image,
    required this.description,
    required this.rating,
    required this.page,
    required this.language,
    required this.author,
    required this.year,
    required this.category,
    this.isFavorite = false,
  });
}

List<Book> listBook = [
  Book(
    name: "Clean Architecture",
    author: "Robert C. Martin",
    image: "images/book1.jpg",
    description:
        "Panduan arsitektur software modern dengan prinsip SOLID dan clean code.",
    rating: 4.5,
    page: 432,
    language: "English",
    year: 2017,
    category: "Software Engineering",
  ),

  Book(
    name: "Designing Data-Intensive Applications",
    author: "Martin Kleppmann",
    image: "images/book2.jpg",
    description:
        "Membahas sistem skala besar, database, distributed system, dan reliability.",
    rating: 4.7,
    page: 616,
    language: "English",
    year: 2017,
    category: "Software Engineering",
  ),

  Book(
    name: "Refactoring (2nd Edition)",
    author: "Martin Fowler",
    image: "images/book3.jpg",
    description:
        "Teknik memperbaiki struktur kode tanpa mengubah perilaku program.",
    rating: 4.6,
    page: 448,
    language: "English",
    year: 2018,
    category: "Software Engineering",
  ),

  Book(
    name: "The Pragmatic Programmer (20th Ed)",
    author: "Andrew Hunt & David Thomas",
    image: "images/book4.jpg",
    description:
        "Best practice pengembangan software modern untuk developer profesional.",
    rating: 4.8,
    page: 352,
    language: "English",
    year: 2019,
    category: "Software Engineering",
  ),

  Book(
    name: "Software Engineering at Google",
    author: "Titus Winters",
    image: "images/book5.jpg",
    description:
        "Praktik engineering skala besar berdasarkan pengalaman Google.",
    rating: 4.6,
    page: 584,
    language: "English",
    year: 2020,
    category: "Software Engineering",
  ),

  Book(
    name: "Accelerate",
    author: "Nicole Forsgren",
    image: "images/book6.jpg",
    description:
        "Riset tentang DevOps dan performa tim software berkinerja tinggi.",
    rating: 4.5,
    page: 288,
    language: "English",
    year: 2018,
    category: "Software Engineering",
  ),

  Book(
    name: "The DevOps Handbook (2nd Ed)",
    author: "Gene Kim",
    image: "images/book7.jpg",
    description: "Panduan implementasi DevOps dalam organisasi teknologi.",
    rating: 4.6,
    page: 480,
    language: "English",
    year: 2021,
    category: "Software Engineering",
  ),

  Book(
    name: "Microservices Patterns",
    author: "Chris Richardson",
    image: "images/book8.jpg",
    description: "Strategi dan pola desain arsitektur microservices modern.",
    rating: 4.4,
    page: 520,
    language: "English",
    year: 2018,
    category: "Software Engineering",
  ),

  Book(
    name: "Effective TypeScript",
    author: "Dan Vanderkam",
    image: "images/book9.jpg",
    description:
        "Best practice penggunaan TypeScript untuk aplikasi skala besar.",
    rating: 4.5,
    page: 250,
    language: "English",
    year: 2019,
    category: "Software Engineering",
  ),

  Book(
    name: "Programming Rust (2nd Ed)",
    author: "Jim Blandy",
    image: "images/book10.jpg",
    description: "Panduan lengkap bahasa Rust untuk sistem programming modern.",
    rating: 4.7,
    page: 622,
    language: "English",
    year: 2021,
    category: "Software Engineering",
  ),
];
