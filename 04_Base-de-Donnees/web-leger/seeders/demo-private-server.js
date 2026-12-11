module.exports = {
  up: async (queryInterface, Sequelize) => {
    await queryInterface.bulkInsert('private_server', [
      {
        id: 1,
        ip: '192.168.2.10',
        port: 25565,
      },
      {
        id: 2,
        ip: '192.168.2.20',
        port: 3000,
      },
    ]);
  },

  down: async (queryInterface, Sequelize) => {
    return queryInterface.bulkDelete('private_server', null, {});
  },
};
