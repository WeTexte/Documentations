module.exports = {
  up: async (queryInterface, Sequelize) => {
    await queryInterface.bulkInsert('saved_public_server', [
      {
        userId: 1,
        publicServerId: 1,
      },
      {
        userId: 1,
        publicServerId: 2,
      },
      {
        userId: 2,
        publicServerId: 3,
      },
    ]);
  },

  down: async (queryInterface, Sequelize) => {
    return queryInterface.bulkDelete('saved_public_server', null, {});
  },
};
