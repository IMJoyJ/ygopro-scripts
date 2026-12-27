--黄鉄の愚騎士
-- 效果：
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：这张卡在手卡·墓地存在的场合，以「黄铁之愚骑士」以外的自己场上1只地·炎属性的战士族怪兽为对象才能发动。那只怪兽回到手卡，这张卡特殊召唤。那之后，在对方场上把1只「黄铁衍生物」（战士族·炎·4星·攻0/守2000）守备表示特殊召唤。
-- ②：自己·对方的战斗阶段才能发动。从手卡把1只战士族怪兽特殊召唤。
local s,id,o=GetID()
-- 初始化卡片效果，注册①的从手卡·墓地弹自己战士族怪兽并特召自身与对方衍生物的起动效果e1，以及②的战斗阶段从手卡特召战士族怪兽的诱发即时效果e2
function s.initial_effect(c)
	-- 这个卡名的①②的效果1回合各能使用1次。①：这张卡在手卡·墓地存在的场合，以「黄铁之愚骑士」以外的自己场上1只地·炎属性的战士族怪兽为对象才能发动。那只怪兽回到手卡，这张卡特殊召唤。那之后，在对方场上把1只「黄铁衍生物」（战士族·炎·4星·攻0/守2000）守备表示特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))  --"这张卡特殊召唤"
	e1:SetCategory(CATEGORY_TOHAND+CATEGORY_SPECIAL_SUMMON+CATEGORY_TOKEN)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetRange(LOCATION_HAND+LOCATION_GRAVE)
	e1:SetCountLimit(1,id)
	e1:SetTarget(s.thtg)
	e1:SetOperation(s.thop)
	c:RegisterEffect(e1)
	-- 这个卡名的①②的效果1回合各能使用1次。②：自己·对方的战斗阶段才能发动。从手卡把1只战士族怪兽特殊召唤。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))  --"从手卡特殊召唤"
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1,id+o)
	e2:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_BATTLE_START+TIMING_BATTLE_END)
	e2:SetCondition(s.spcon)
	e2:SetTarget(s.sptg)
	e2:SetOperation(s.spop)
	c:RegisterEffect(e2)
end
-- 定义①效果的取对象过滤函数：判定是否为「黄铁之愚骑士」以外的表侧表示地·炎属性战士族怪兽、能否回手，且其离场后tp方仍有可用怪兽区
function s.thfilter(c,tp)
	-- 检查怪兽表侧表示、卡名不是本卡、种族为战士族、属性为地或炎、可以回到手卡，并且该怪兽离开后tp方至少有1个可用怪兽区
	return c:IsFaceup() and not c:IsCode(id) and c:IsRace(RACE_WARRIOR) and c:IsAttribute(ATTRIBUTE_EARTH+ATTRIBUTE_FIRE) and c:IsAbleToHand() and Duel.GetMZoneCount(tp,c)>0
end
-- ①效果的发动对象处理函数（thtg）：检查合法目标、自身特召与对方衍生物特召条件，选择目标并登记操作信息
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	local c=e:GetHandler()
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp) and s.thfilter(chkc,tp) end
	-- 发动合法性检查：确认自己场上存在可作为①效果对象的怪兽（此处已传入tp），且这张卡本身可以被特殊召唤
	if chk==0 then return Duel.IsExistingTarget(s.thfilter,tp,LOCATION_MZONE,0,1,nil,tp) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
		-- 检查自己（tp）是否可以将1只「黄铁衍生物」（战士族·炎·4星·攻0/守2000）以表侧守备表示特殊召唤到对方（1-tp）场上
		and Duel.IsPlayerCanSpecialSummonMonster(tp,id+o,0,TYPES_TOKEN_MONSTER,0,2000,4,RACE_WARRIOR,ATTRIBUTE_FIRE,POS_FACEUP_DEFENSE,1-tp)
		-- 检查对方（1-tp）场上至少有1个可用怪兽区用于特殊召唤衍生物
		and Duel.GetLocationCount(1-tp,LOCATION_MZONE)>0 end
	-- 向自己玩家发送提示消息，提示选择要回到手卡的卡片
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
	-- 【真实缺陷 / LUA110】让玩家tp在自己怪兽区选择1只满足s.thfilter的对象怪兽，但漏传了额外参数tp（应为Duel.SelectTarget(tp,s.thfilter,tp,LOCATION_MZONE,0,1,1,nil,tp)）。经核实ocgcore libduel.cpp:1976，Duel.GetMZoneCount(nil,c)会用lua_tointeger将nil转为0（玩家0），导致tp=1时误检查对方玩家0而非自身的可用怪兽区：若玩家0格满而玩家1有空位，会因无可选卡与chk==0检查不一致；若玩家1格满而玩家0有空位，则会误放行无法腾出格子的对象导致后续特召失败
	local g=Duel.SelectTarget(tp,s.thfilter,tp,LOCATION_MZONE,0,1,1,nil)
	-- 登记效果处理信息：预计将所选对象怪兽g（1张）回到手卡
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,g,1,0,0)
	-- 登记效果处理信息：预计将这张卡c（1只）特殊召唤
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,c,1,0,0)
	if e:GetHandler():IsLocation(LOCATION_GRAVE) then
		-- 若发动时这张卡位于墓地，额外登记CATEGORY_LEAVE_GRAVE操作信息以供王家长眠之谷等检测
		Duel.SetOperationInfo(0,CATEGORY_LEAVE_GRAVE,e:GetHandler(),1,0,0)
	end
end
-- ①效果的处理函数（thop）：依次将对象回手、特召这张卡，成功后再在对方场上守备表示特殊召唤1只「黄铁衍生物」
function s.thop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取①效果发动时选取的对象怪兽tc
	local tc=Duel.GetFirstTarget()
	-- 确认对象怪兽tc仍与效果有关联且为怪兽，将其以效果原因返回手卡并确认实际回到了手卡（若回额外卡组等则不继续处理）
	if tc:IsRelateToEffect(e) and tc:IsType(TYPE_MONSTER) and Duel.SendtoHand(tc,nil,REASON_EFFECT)>0 and tc:IsLocation(LOCATION_HAND)
		-- 确认这张卡c仍与效果有关联，以表侧表示将其特殊召唤到自己场上并确认成功
		and c:IsRelateToEffect(e) and Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)>0
		-- 再次检查自己是否可以将「黄铁衍生物」（战士族·炎·4星·攻0/守2000）表侧守备表示特殊召唤到对方场上
		and Duel.IsPlayerCanSpecialSummonMonster(tp,id+o,0,TYPES_TOKEN_MONSTER,0,2000,4,RACE_WARRIOR,ATTRIBUTE_FIRE,POS_FACEUP_DEFENSE,1-tp)
		-- 再次检查对方（1-tp）场上是否仍有可用怪兽区
		and Duel.GetLocationCount(1-tp,LOCATION_MZONE)>0 then
		-- 插入效果中断，使「那之后」的衍生物特殊召唤与前面的回手、特召视为不同时处理
		Duel.BreakEffect()
		-- 为玩家tp创建1张「黄铁衍生物」（id+o）卡片对象
		local token=Duel.CreateToken(tp,id+o)
		-- 将「黄铁衍生物」以表侧守备表示特殊召唤到对方（1-tp）场上
		Duel.SpecialSummon(token,0,tp,1-tp,false,false,POS_FACEUP_DEFENSE)
	end
end
-- 定义②效果的发动条件函数：检查当前是否处于双方任意一方的战斗阶段
function s.spcon(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前决斗所处的阶段编号
	local ph=Duel.GetCurrentPhase()
	return ph>=PHASE_BATTLE_START and ph<=PHASE_BATTLE
end
-- 定义②效果的手卡过滤函数：检查是否为战士族怪兽且能由tp以效果方式特殊召唤
function s.spfilter(c,e,tp)
	return c:IsRace(RACE_WARRIOR) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- ②效果的处理对象与合法性检查函数：确认自己场上有可用怪兽区且手卡存在可特召的战士族怪兽，并登记操作信息
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己（tp）场上至少有1个可用怪兽区
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 检查自己手卡中是否存在至少1只满足s.spfilter的战士族怪兽
		and Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_HAND,0,1,nil,e,tp) end
	-- 登记效果处理信息：预计从自己手卡特殊召唤1只怪兽
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_HAND)
end
-- ②效果的处理函数（spop）：从自己手卡选择1只战士族怪兽并表侧表示特殊召唤
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 处理时再次检查自己（tp）场上是否仍有可用怪兽区，若无则直接结束处理
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	-- 向自己玩家发送提示消息，提示选择要特殊召唤的卡片
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让玩家tp从自己手卡中选择1只满足s.spfilter的战士族怪兽（已正确传入e和tp）
	local g=Duel.SelectMatchingCard(tp,s.spfilter,tp,LOCATION_HAND,0,1,1,nil,e,tp)
	if g:GetCount()>0 then
		-- 将所选怪兽以表侧表示特殊召唤到自己（tp）场上
		Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)
	end
end
