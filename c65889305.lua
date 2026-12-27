--ARG☆S－紫電のテュデル
-- 效果：
-- ①：只要这张卡在魔法与陷阱区域存在，自己场上的战士族怪兽的攻击力·守备力上升500。
-- ②：1回合1次，丢弃1张手卡才能发动。这张卡变成持有以下效果的效果怪兽（战士族·光·4星·攻/守2000）在怪兽区域特殊召唤（也当作陷阱卡使用）。那之后，可以从卡组把「阿尔戈☆群星-紫电的堤丢尔」以外的1张「阿尔戈☆群星」卡加入手卡。
-- ●自己·对方回合1次，可以发动。这张卡在自己的魔法与陷阱区域表侧表示放置。
local s,id,o=GetID()
-- 初始化卡片效果：注册陷阱发动e1、场上战士族加攻e2、加守e3、二速特招并可选检索e4以及怪兽区回置魔陷区e5
function s.initial_effect(c)
	-- 作为永续陷阱卡发动，可在伤害计算前之外的自由时点（含伤害步骤）表侧发动
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetProperty(EFFECT_FLAG_DAMAGE_STEP)
	e1:SetHintTiming(TIMING_DAMAGE_STEP)
	-- 限制e1在伤害步骤中仅能于伤害计算前发动（aux.dscon）
	e1:SetCondition(aux.dscon)
	c:RegisterEffect(e1)
	-- ①：只要这张卡在魔法与陷阱区域存在，自己场上的战士族怪兽的攻击力·守备力上升500。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD)
	e2:SetCode(EFFECT_UPDATE_ATTACK)
	e2:SetRange(LOCATION_SZONE)
	e2:SetTargetRange(LOCATION_MZONE,0)
	-- 将e2（及克隆后的e3）的影响对象限定为自己怪兽区域的战士族怪兽
	e2:SetTarget(aux.TargetBoolFunction(Card.IsRace,RACE_WARRIOR))
	e2:SetValue(500)
	c:RegisterEffect(e2)
	local e3=e2:Clone()
	e3:SetCode(EFFECT_UPDATE_DEFENSE)
	c:RegisterEffect(e3)
	-- ②：1回合1次，丢弃1张手卡才能发动。这张卡变成持有以下效果的效果怪兽（战士族·光·4星·攻/守2000）在怪兽区域特殊召唤（也当作陷阱卡使用）。那之后，可以从卡组把「阿尔戈☆群星-紫电的堤丢尔」以外的1张「阿尔戈☆群星」卡加入手卡。（注：本段第27行误把SetDescription写到了e3上）
	local e4=Effect.CreateEffect(c)
	-- 【真实脚本缺陷/YGO324】此处变量名复制粘贴漏改：e3已于第25行完成注册（守备力上升500的永续效果），本行却再次调用e3:SetDescription，既污染了已注册的e3，又导致正在配置的e4（②特招并检索效果）缺少效果描述文本。正确写法应改为e4:SetDescription(aux.Stringid(id,0))
	e3:SetDescription(aux.Stringid(id,0))  --"特殊召唤"
	e4:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_SEARCH+CATEGORY_TOHAND)
	e4:SetType(EFFECT_TYPE_QUICK_O)
	e4:SetRange(LOCATION_SZONE)
	e4:SetCode(EVENT_FREE_CHAIN)
	e4:SetCountLimit(1)
	e4:SetHintTiming(0,TIMING_END_PHASE)
	e4:SetCost(s.spcost)
	e4:SetTarget(s.sptg)
	e4:SetOperation(s.spop)
	c:RegisterEffect(e4)
	-- ●自己·对方回合1次，可以发动。这张卡在自己的魔法与陷阱区域表侧表示放置。
	local e5=Effect.CreateEffect(c)
	e5:SetDescription(aux.Stringid(id,1))  --"表侧表示放置"
	e5:SetType(EFFECT_TYPE_QUICK_O)
	e5:SetRange(LOCATION_MZONE)
	e5:SetCode(EVENT_FREE_CHAIN)
	e5:SetCountLimit(1)
	e5:SetHintTiming(0,TIMING_MAIN_END)
	e5:SetCondition(s.setcon)
	e5:SetTarget(s.settg)
	e5:SetOperation(s.setop)
	c:RegisterEffect(e5)
end
-- 定义②效果的发动代价函数：丢弃自己1张可丢弃的手卡
function s.spcost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动检测时检查自己手卡是否存在至少1张可丢弃的卡
	if chk==0 then return Duel.IsExistingMatchingCard(Card.IsDiscardable,tp,LOCATION_HAND,0,1,nil) end
	-- 让玩家选择并丢弃1张手卡作为发动代价
	Duel.DiscardHand(tp,Card.IsDiscardable,1,1,REASON_COST+REASON_DISCARD)
end
-- 定义②效果的发动检测函数：检查自己怪兽区有空位、本回合未通过标记限制且能以陷阱怪兽身份特殊召唤自身
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	-- 检查自己怪兽区域是否有空位，且这张卡没有登记过本回合已发动该效果的标记
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and c:GetFlagEffect(id)==0
		-- 检查玩家是否能将这张卡作为「阿尔戈☆群星」效果怪兽（战士族·光·4星·攻/守2000，兼具陷阱类型）特殊召唤
		and Duel.IsPlayerCanSpecialSummonMonster(tp,id,0x1c1,TYPES_EFFECT_TRAP_MONSTER,2000,2000,4,RACE_WARRIOR,ATTRIBUTE_LIGHT) end
	c:RegisterFlagEffect(id,RESET_EVENT+RESETS_STANDARD-RESET_TOFIELD-RESET_LEAVE-RESET_TURN_SET+RESET_PHASE+PHASE_END,0,1)
	-- 声明本次连锁将这张卡特殊召唤的操作信息
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
end
-- 定义②效果的检索过滤函数：「阿尔戈☆群星-紫电的堤丢尔」以外且可加入手卡的「阿尔戈☆群星」卡
function s.thfilter(c)
	return not c:IsCode(id) and c:IsSetCard(0x1c1) and c:IsAbleToHand()
end
-- 定义②效果的处理函数：将自身作为效果怪兽·陷阱卡特殊召唤，之后可选从卡组把同名卡以外的1张「阿尔戈☆群星」卡加入手卡
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 处理时再次确认玩家能否以指定参数特殊召唤该陷阱怪兽，不满足则终止
	if not Duel.IsPlayerCanSpecialSummonMonster(tp,id,0x1c1,TYPES_EFFECT_TRAP_MONSTER,2000,2000,4,RACE_WARRIOR,ATTRIBUTE_LIGHT) then return end
	c:AddMonsterAttribute(TYPE_EFFECT+TYPE_TRAP)
	-- 以自身效果特殊召唤（SUMMON_VALUE_SELF）这张卡到自己怪兽区域并判断是否成功
	if Duel.SpecialSummon(c,SUMMON_VALUE_SELF,tp,tp,true,false,POS_FACEUP)~=0
		-- 检查自己卡组是否存在满足检索条件的「阿尔戈☆群星」卡
		and Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK,0,1,nil)
		-- 询问玩家是否要从卡组将1张「阿尔戈☆群星」卡加入手卡
		and Duel.SelectYesNo(tp,aux.Stringid(id,2)) then  --"是否把卡加入手卡？"
		-- 提示玩家选择要加入手卡的「阿尔戈☆群星」卡
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
		-- 让玩家从自己卡组选择1张满足条件的「阿尔戈☆群星」卡
		local g=Duel.SelectMatchingCard(tp,s.thfilter,tp,LOCATION_DECK,0,1,1,nil)
		if g:GetCount()>0 then
			-- 中断效果处理，使之后的检索操作与前面的特殊召唤视为不同时进行
			Duel.BreakEffect()
			-- 将选中的「阿尔戈☆群星」卡加入持有者手卡
			Duel.SendtoHand(g,nil,REASON_EFFECT)
			-- 将加入手卡的卡向对方玩家公开确认
			Duel.ConfirmCards(1-tp,g)
		end
	end
end
-- 定义怪兽区域效果e5的发动条件函数：未被战斗破坏且是以自身效果（SUMMON_VALUE_SELF）特殊召唤的
function s.setcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return not c:IsStatus(STATUS_BATTLE_DESTROYED) and c:GetSummonType()==SUMMON_TYPE_SPECIAL+SUMMON_VALUE_SELF
end
-- 定义e5的发动检测函数：检查自己魔法与陷阱区域有空位且这张卡可以被放置到场上
function s.settg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己魔法与陷阱区域是否存在至少1个空位
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_SZONE)>0
		and e:GetHandler():IsCanBePlacedOnField() end
end
-- 定义e5的处理函数：若魔陷区仍有空位且自身与效果相关，则表侧表示移动至自己魔法与陷阱区域
function s.setop(e,tp,eg,ep,ev,re,r,rp)
	-- 处理时检查自己魔法与陷阱区域是否已无空位，若无则终止
	if Duel.GetLocationCount(tp,LOCATION_SZONE)<=0 then return end
	local c=e:GetHandler()
	if c:IsRelateToEffect(e) then
		-- 将这张卡表侧表示移动到自己的魔法与陷阱区域并立即适用其效果
		Duel.MoveToField(c,tp,tp,LOCATION_SZONE,POS_FACEUP,true)
	end
end
