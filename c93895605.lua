--ヘイト・バスター
-- 效果：
-- ①：自己的恶魔族怪兽被选择作为攻击对象时，以1只攻击怪兽和那1只攻击对象怪兽为对象才能发动。那只攻击怪兽和那只攻击对象怪兽2只破坏，给与对方破坏的攻击怪兽的原本攻击力数值的伤害。
function c93895605.initial_effect(c)
	-- ①：自己的恶魔族怪兽被选择作为攻击对象时，以1只攻击怪兽和那1只攻击对象怪兽为对象才能发动。那只攻击怪兽和那只攻击对象怪兽2只破坏，给与对方破坏的攻击怪兽的原本攻击力数值的伤害。（注：脚本在SetCategory、破坏成功数量判断及原本攻击力读取上均存在真实缺陷，详见第35/37行注释）
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_DESTROY)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_BE_BATTLE_TARGET)
	e1:SetCondition(c93895605.condition)
	e1:SetTarget(c93895605.target)
	e1:SetOperation(c93895605.activate)
	c:RegisterEffect(e1)
end
-- 发动条件：被选为攻击对象的怪兽属于自己控制、为表侧表示且种族为恶魔族
function c93895605.condition(e,tp,eg,ep,ev,re,r,rp)
	local tc=eg:GetFirst()
	return tc:IsControler(tp) and tc:IsFaceup() and tc:IsRace(RACE_FIEND)
end
-- 目标选择与发动检测函数：不允许对象转移(chkc返回false)，检查攻击怪兽与攻击对象怪兽是否均在场上且均可成为本效果对象，并将这2只设为对象
function c93895605.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return false end
	-- 获取此次战斗的攻击怪兽
	local a=Duel.GetAttacker()
	-- 获取此次战斗的攻击对象怪兽
	local d=Duel.GetAttackTarget()
	if chk==0 then return a:IsOnField() and a:IsCanBeEffectTarget(e)
		and d:IsOnField() and d:IsCanBeEffectTarget(e) end
	local g=Group.FromCards(a,d)
	-- 将攻击怪兽a与攻击对象怪兽d组成的卡片组设为当前连锁的对象
	Duel.SetTargetCard(g)
	-- 声明当前连锁的操作信息：将选中的2只对象怪兽破坏（注：第6行SetCategory漏设CATEGORY_DAMAGE，此处也未声明CATEGORY_DAMAGE操作信息）
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,2,0,0)
end
-- 效果处理函数：校验2只对象是否仍与本效果关联等条件后执行破坏并给予对方伤害（注：第35-37行存在未检查破坏数量是否为2及未读取原本攻击力的真实缺陷，详见对应注释）
function c93895605.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 获取此次战斗的攻击怪兽
	local a=Duel.GetAttacker()
	-- 获取此次战斗的攻击对象怪兽
	local d=Duel.GetAttackTarget()
	-- 获取当前连锁指定的2只对象怪兽卡片组
	local g=Duel.GetChainInfo(0,CHAININFO_TARGET_CARDS)
	if a:IsRelateToEffect(e) and a:IsAttackable() and not a:IsStatus(STATUS_ATTACK_CANCELED)
		and d:IsFaceup() and d:IsRelateToEffect(e) then
		-- 将作为对象的攻击怪兽和攻击对象怪兽破坏【脚本缺陷】未校验返回值Duel.Destroy(g,REASON_EFFECT)==2，后续仅判断not a:IsOnField()；依官方裁定只有2只均被破坏成功时才给予伤害，若仅破坏攻击怪兽而己方恶魔族怪兽因代破/抗性留场仍会错误扣血
		Duel.Destroy(g,REASON_EFFECT)
		if not a:IsOnField() then
			-- 【脚本缺陷 YGO402 + 裁定缺陷】①e1:SetCategory(CATEGORY_DESTROY)漏掉CATEGORY_DAMAGE（第6行），影响连锁中对伤害效果的类别检测；②此处应仅在2只对象全部破坏成功(Destroy返回值==2)时执行；③使用a:GetAttack()而非原本攻击力，依官方裁定fid=93，「阿波菲斯的化神」等陷阱怪兽破坏送墓后变回永续陷阱，GetAttack()无法取到其原本攻击力1600，应改为按原本攻击力（如a:GetTextAttack()或破坏前记录原本攻击力）计算伤害
			Duel.Damage(1-tp,a:GetAttack(),REASON_EFFECT)
		end
	end
end
