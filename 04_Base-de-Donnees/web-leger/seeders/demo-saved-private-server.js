module.exports = {
  up: async (queryInterface, Sequelize) => {
    await queryInterface.bulkInsert('saved_private_server', [
      {
        userId: 1,
        privateServerId: 1,
      },
      {
        userId: 2,
        privateServerId: 2,
      },
    ]);
  },

  down: async (queryInterface, Sequelize) => {
    return queryInterface.bulkDelete('saved_private_server', null, {});
  },
};
