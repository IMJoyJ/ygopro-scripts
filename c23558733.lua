--フェニキシアン・クラスター・アマリリス
-- 效果：
-- 这张卡不用「凤凰花种」或者这张卡的效果不能特殊召唤。这张卡攻击的场合，伤害计算后破坏。自己场上存在的这张卡被破坏送去墓地时，给与对方基本分800分伤害。自己的结束阶段时这张卡在墓地存在的场合，可以把自己墓地存在的1只植物族怪兽从游戏中除外，这张卡从墓地守备表示特殊召唤。
function c23558733.initial_effect(c)
	-- 这张卡不用「凤凰花种」或者这张卡的效果不能特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_SPSUMMON_CONDITION)
	-- 设置特殊召唤条件值为aux.FALSE，禁止一切常规特殊召唤（必须通过无视召唤条件的「凤凰花种」或自身④效果的true参数特召）。
	e1:SetValue(aux.FALSE)
	c:RegisterEffect(e1)
	-- 这张卡攻击的场合，伤害计算后破坏。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_CONTINUOUS)
	e2:SetCode(EVENT_BATTLED)
	e2:SetOperation(c23558733.desop)
	c:RegisterEffect(e2)
	-- 自己场上存在的这张卡被破坏送去墓地时，给与对方基本分800分伤害。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(23558733,0))  --"对于对方800伤害"
	e3:SetCategory(CATEGORY_DAMAGE)
	e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
	e3:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e3:SetCode(EVENT_TO_GRAVE)
	e3:SetCondition(c23558733.damcon)
	e3:SetTarget(c23558733.damtg)
	e3:SetOperation(c23558733.damop)
	c:RegisterEffect(e3)
	-- 自己的结束阶段时这张卡在墓地存在的场合，可以把自己墓地存在的1只植物族怪兽从游戏中除外，这张卡从墓地守备表示特殊召唤。
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(23558733,1))  --"特殊召唤"
	e4:SetType(EFFECT_TYPE_TRIGGER_O+EFFECT_TYPE_FIELD)
	e4:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e4:SetCode(EVENT_PHASE+PHASE_END)
	e4:SetRange(LOCATION_GRAVE)
	e4:SetCountLimit(1)
	e4:SetCondition(c23558733.spcon)
	e4:SetCost(c23558733.spcost)
	e4:SetTarget(c23558733.sptg)
	e4:SetOperation(c23558733.spop)
	c:RegisterEffect(e4)
end
-- 攻击自毁效果处理函数：这张卡作为攻击怪兽且未被战斗破坏时，在伤害计算后将其自身以效果破坏。
function c23558733.desop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 判断这张卡是否为本次战斗的攻击怪兽，且尚未处于战斗破坏状态。
	if c==Duel.GetAttacker() and not c:IsStatus(STATUS_BATTLE_DESTROYED) then
		-- 将这张卡以效果破坏。
		Duel.Destroy(c,REASON_EFFECT)
	end
end
-- 伤害效果发动条件：这张卡此前在自己场上受自己控制，且因破坏原因送去墓地。
function c23558733.damcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsPreviousControler(tp) and bit.band(r,REASON_DESTROY)~=0
		and e:GetHandler():IsPreviousLocation(LOCATION_ONFIELD)
end
-- 伤害效果目标函数：指定对方玩家为对象并设置造成800点效果伤害的参数与操作信息。
function c23558733.damtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 将当前连锁的对象玩家设置为对方。
	Duel.SetTargetPlayer(1-tp)
	-- 将当前连锁的对象参数设置为800（伤害值）。
	Duel.SetTargetParam(800)
	-- 设置效果伤害的操作信息（目标玩家为对方，伤害量800）。
	Duel.SetOperationInfo(0,CATEGORY_DAMAGE,nil,0,1-tp,800)
end
-- 伤害效果处理函数：读取连锁目标玩家与伤害数值，给予对方800点效果伤害。
function c23558733.damop(e,tp,eg,ep,ev,re,r,rp)
	-- 从当前连锁信息中取出对象玩家p和对象参数d。
	local p,d=Duel.GetChainInfo(0,CHAININFO_TARGET_PLAYER,CHAININFO_TARGET_PARAM)
	-- 以效果伤害给予目标玩家p共d点（800点）基本分伤害。
	Duel.Damage(p,d,REASON_EFFECT)
end
-- 过滤函数：筛选可作为代价除外的植物族怪兽。
function c23558733.cfilter(c)
	return c:IsRace(RACE_PLANT) and c:IsAbleToRemoveAsCost()
end
-- 苏生效果发动条件：确认当前是自己的回合（配合EVENT_PHASE+PHASE_END即为自己的结束阶段）。
function c23558733.spcon(e,tp,eg,ep,ev,re,r,rp)
	-- 检查当前回合玩家是否为自己。
	return Duel.GetTurnPlayer()==tp
end
-- 苏生效果代价函数：确认自己墓地存在除这张卡以外的至少1只可除外植物族怪兽，并选择1只表侧表示除外。
function c23558733.spcost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己墓地是否存在除自身以外的至少1只可作为代价除外的植物族怪兽。
	if chk==0 then return Duel.IsExistingMatchingCard(c23558733.cfilter,tp,LOCATION_GRAVE,0,1,e:GetHandler()) end
	-- 提示玩家选择要除外的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
	-- 让玩家从自己墓地选择除自身以外的1只植物族怪兽。
	local g=Duel.SelectMatchingCard(tp,c23558733.cfilter,tp,LOCATION_GRAVE,0,1,1,e:GetHandler())
	-- 将选中的植物族怪兽以表侧表示作为代价除外。
	Duel.Remove(g,POS_FACEUP,REASON_COST)
end
-- 苏生效果目标函数：检查自己主要怪兽区是否有空位且这张卡自身可被无视召唤条件特殊召唤，并设置操作信息。
function c23558733.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己主要怪兽区是否至少有1个空格。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 【脚本缺陷/YGO311】检查这张卡能否被本效果无视召唤条件特殊召唤；但对应 spop 仅以守备表示（POS_FACEUP_DEFENSE）特殊召唤，此处 IsCanBeSpecialSummoned 省略了第6参数 sumpos（默认 POS_FACEUP，包含攻击表示），在禁止守备表示特召等表示形式封锁下可能误判为可发动，应显式传入 POS_FACEUP_DEFENSE。
		and e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,true,false) end
	-- 设置特殊召唤的操作信息（目标为这张卡自身，数量1）。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
end
-- 苏生效果处理函数：若这张卡仍与效果保持联系，则将其无视召唤条件以表侧守备表示从墓地特殊召唤。
function c23558733.spop(e,tp,eg,ep,ev,re,r,rp)
	if e:GetHandler():IsRelateToEffect(e) then
		-- 将这张卡以效果无视召唤条件、表侧守备表示特殊召唤到自己场上。
		Duel.SpecialSummon(e:GetHandler(),0,tp,tp,true,false,POS_FACEUP_DEFENSE)
	end
end
