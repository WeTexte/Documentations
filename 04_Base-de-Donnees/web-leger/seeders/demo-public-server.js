module.exports = {
  up: async (queryInterface, Sequelize) => {
    await queryInterface.bulkInsert('public_server', [
      {
        id: 1,
        name: 'Steam Server',
        ip: '192.168.1.10',
        port: 25565,
        serverCategoryId: 1,
      },
      {
        id: 2,
        name: 'Dev Server',
        ip: '192.168.1.20',
        port: 3000,
        serverCategoryId: 2,
      },
      {
        id: 3,
        name: 'Community Server',
        ip: '192.168.1.30',
        port: 8080,
        serverCategoryId: 3,
      },
    ]);
  },

  down: async (queryInterface, Sequelize) => {
    return queryInterface.bulkDelete('public_server', null, {});
  },
};
