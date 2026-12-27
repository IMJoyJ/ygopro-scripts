--白騎士団のロード
-- 效果：
-- 这个卡名的①的效果1回合只能使用1次。
-- ①：从自己墓地把3只怪兽除外才能发动。这张卡从手卡特殊召唤。那之后，可以从以下效果选1个适用。
-- ●从手卡·卡组把1只「白夜」怪兽特殊召唤。
-- ●从卡组把1张「白之衣」加入手卡。
-- ②：这张卡和对方怪兽进行战斗的攻击宣言时发动。那只对方怪兽的攻击力变成0。
-- ③：这张卡被对方破坏的场合发动。给与对方1000伤害。
local s,id,o=GetID()
-- 注册白骑士团的领主的卡名关联（白之衣）以及①（墓地除外3怪特召并可选后续效果）、②（战斗攻击宣言时将对方怪兽攻击力变0）、③（被对方破坏时造成1000伤害）三个效果
function s.initial_effect(c)
	-- 记录本卡卡文记载了「白之衣」(49306994) 的卡名
	aux.AddCodeList(c,49306994)
	-- 这个卡名的①的效果1回合只能使用1次。①：从自己墓地把3只怪兽除外才能发动。这张卡从手卡特殊召唤。那之后，可以从以下效果选1个适用。●从手卡·卡组把1只「白夜」怪兽特殊召唤。●从卡组把1张「白之衣」加入手卡。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))  --"特殊召唤"
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_DECKDES+CATEGORY_DECK_SPSUMMON+CATEGORY_SEARCH+CATEGORY_TOHAND)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_HAND)
	e1:SetCountLimit(1,id)
	e1:SetCost(s.spcost)
	e1:SetTarget(s.sptg)
	e1:SetOperation(s.spop)
	c:RegisterEffect(e1)
	-- ②：这张卡和对方怪兽进行战斗的攻击宣言时发动。那只对方怪兽的攻击力变成0。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))  --"攻击力变成0"
	e2:SetCode(EVENT_ATTACK_ANNOUNCE)
	e2:SetType(EFFECT_TYPE_QUICK_F)
	e2:SetRange(LOCATION_MZONE)
	e2:SetTarget(s.atktg)
	e2:SetOperation(s.atkop)
	c:RegisterEffect(e2)
	-- ③：这张卡被对方破坏的场合发动。给与对方1000伤害。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,2))  --"给与伤害"
	e3:SetCategory(CATEGORY_DAMAGE)
	-- 【真缺陷/YGO401】卡文③「这张卡被对方破坏的场合发动。给与对方1000伤害。」及官方 FAQ 均明确其为必发诱发效果，但脚本误用了选发类型 EFFECT_TYPE_TRIGGER_O，导致玩家可错误选择不发动且在连锁排序中无法按必发效果优先入连锁；应改为 EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F。
	e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e3:SetProperty(EFFECT_FLAG_DELAY)
	e3:SetCode(EVENT_DESTROYED)
	e3:SetCondition(s.damcon)
	e3:SetTarget(s.damtg)
	e3:SetOperation(s.damop)
	c:RegisterEffect(e3)
end
-- ①效果代价过滤函数：筛选可作为代价除外的怪兽卡
function s.cfilter(c)
	return c:IsType(TYPE_MONSTER) and c:IsAbleToRemoveAsCost()
end
-- ①效果的发动代价：确认自己墓地至少有3只可除外的怪兽，并选择3只表侧除外
function s.spcost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动代价检查：自己墓地是否存在至少3只可作为代价除外的怪兽
	if chk==0 then return Duel.IsExistingMatchingCard(s.cfilter,tp,LOCATION_GRAVE,0,3,nil) end
	-- 向发动玩家发送提示信息：请选择要除外的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
	-- 让玩家从自己墓地恰好选择3只可作为代价除外的怪兽
	local g=Duel.SelectMatchingCard(tp,s.cfilter,tp,LOCATION_GRAVE,0,3,3,nil)
	-- 将选中的3只怪兽以表侧表示除外作为发动代价
	Duel.Remove(g,POS_FACEUP,REASON_COST)
end
-- ①效果的目标判定函数：检查自己怪兽区空位及自身能否特殊召唤，并设置特召操作信息
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	-- 检查自己主要怪兽区是否至少有1个空位
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false) end
	-- 设置操作信息：预计从手卡特殊召唤这张卡自身
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,c,1,0,0)
end
-- ①后续效果过滤函数：筛选可被特殊召唤的「白夜」怪兽
function s.spfilter(c,e,tp)
	return c:IsSetCard(0x1e9) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- ①后续效果过滤函数：筛选可加入手卡的「白之衣」
function s.thfilter(c)
	return c:IsCode(49306994) and c:IsAbleToHand()
end
-- ①效果的处理函数：确认自身仍与连锁相关并特召到自己场上，成功后可选不处理、从手卡·卡组特召1只「白夜」怪兽，或从卡组检索1张「白之衣」
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 若自身仍与当前连锁相关且成功以表侧表示特殊召唤到自己场上，则进入后续可选效果处理
	if c:IsRelateToChain() and Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)~=0 then
		-- 判断①后续选项1是否可行：自己主要怪兽区是否有空位
		local b1=Duel.GetLocationCount(tp,LOCATION_MZONE)>0
			-- 判断①后续选项1是否可行：手卡或卡组是否存在可特召的「白夜」怪兽
			and Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_HAND+LOCATION_DECK,0,1,nil,e,tp)
		-- 判断①后续选项2是否可行：卡组是否存在可加入手卡的「白之衣」
		local b2=Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK,0,1,nil)
		local op=0
		if b1 or b2 then
			-- 弹出选项对话框，让玩家在“不处理效果”、特召「白夜」怪兽与检索「白之衣」之间选择1项
			op=aux.SelectFromOptions(tp,
				{true,aux.Stringid(id,3),0},  --"不处理效果"
				{b1,aux.Stringid(id,4),1},  --"特殊召唤"
				{b2,aux.Stringid(id,5),2})  --"加入手卡"
		end
		if op~=0 then
			-- 若选择了后续效果则插入 BreakEffect，使自身特召与后续效果视为非同时处理（符合官方 FAQ）
			Duel.BreakEffect()
		end
		if op==1 then
			-- 向发动玩家发送提示信息：请选择要特殊召唤的卡
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
			-- 让玩家从手卡或卡组选择1只满足条件的「白夜」怪兽
			local g=Duel.SelectMatchingCard(tp,s.spfilter,tp,LOCATION_HAND+LOCATION_DECK,0,1,1,nil,e,tp)
			if g:GetCount()>0 then
				-- 将选中的「白夜」怪兽以表侧表示特殊召唤到自己场上
				Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)
			end
		elseif op==2 then
			-- 向发动玩家发送提示信息：请选择要加入手牌的卡
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
			-- 让玩家从卡组选择1张「白之衣」
			local g=Duel.SelectMatchingCard(tp,s.thfilter,tp,LOCATION_DECK,0,1,1,nil)
			if g:GetCount()>0 then
				-- 将选中的「白之衣」加入手卡
				Duel.SendtoHand(g,nil,REASON_EFFECT)
				-- 向对方玩家展示加入手卡的「白之衣」
				Duel.ConfirmCards(1-tp,g)
			end
		end
	end
end
-- ②效果的目标函数：在自身与对方怪兽进行战斗的攻击宣言时判定发动条件（防重复连锁），并将对方战斗怪兽记为当前连锁对象
function s.atktg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		local c=e:GetHandler()
		-- 获取本次攻击宣言中的攻击怪兽
		local a=Duel.GetAttacker()
		-- 获取本次攻击宣言中的被攻击怪兽
		local at=Duel.GetAttackTarget()
		return (a==c and at or at==c)
			and not c:IsStatus(STATUS_CHAINING)
	end
	-- 将这张卡的战斗对手怪兽设为本次连锁的广义对象（不取对象但建立联系）
	Duel.SetTargetCard(e:GetHandler():GetBattleTarget())
end
-- ②效果的处理函数：若对方战斗怪兽仍与连锁相关、表侧表示、属于对方且攻击力大于0，则将其攻击力变为0
function s.atkop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取本次连锁记录的战斗对手怪兽
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToChain() and tc:IsFaceup() and tc:IsControler(1-tp) and tc:GetAttack()>0 then
		-- 那只对方怪兽的攻击力变成0。
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_SET_ATTACK_FINAL)
		e1:SetValue(0)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		tc:RegisterEffect(e1)
	end
end
-- ③效果的发动条件：确认破坏发起者为对方且这张卡被破坏前的控制者为自己
function s.damcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return rp==1-tp and c:IsPreviousControler(tp)
end
-- ③效果的目标函数：必发（脚本误写为选发）无需额外条件，设置对象玩家为对方、伤害参数为1000及伤害操作信息
function s.damtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 设置本次连锁的对象玩家为对方
	Duel.SetTargetPlayer(1-tp)
	-- 设置本次连锁的数值参数为1000
	Duel.SetTargetParam(1000)
	-- 设置操作信息：预计给与对方1000点效果伤害
	Duel.SetOperationInfo(0,CATEGORY_DAMAGE,nil,0,1-tp,1000)
end
-- ③效果的处理函数：读取对象玩家与伤害参数并对对方造成1000点效果伤害
function s.damop(e,tp,eg,ep,ev,re,r,rp)
	-- 从当前连锁信息读取目标玩家 p 与伤害数值 d
	local p,d=Duel.GetChainInfo(0,CHAININFO_TARGET_PLAYER,CHAININFO_TARGET_PARAM)
	-- 以效果伤害原因给与玩家 p（对方）d（1000）点伤害
	Duel.Damage(p,d,REASON_EFFECT)
end
