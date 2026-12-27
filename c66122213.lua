--ヘル・ダイブ・ボンバー
-- 效果：
-- 调整＋调整以外的怪兽1只以上
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：自己·对方的主要阶段2才能发动。场上的表侧表示怪兽全部破坏，给与对方破坏的怪兽的原本等级合计×200伤害。
-- ②：这张卡被战斗·效果破坏的场合，以自己墓地1只5星以下的机械族怪兽为对象才能发动。那只怪兽守备表示特殊召唤。
local s,id,o=GetID()
-- 初始化卡片效果：注册同调召唤手续及复活限制，并注册①（主要阶段2二速炸表侧怪兽并烧血）与②（被战破·效破场合苏生自己墓地5星以下机械族怪兽）
function s.initial_effect(c)
	-- 调整＋调整以外的怪兽1只以上
	aux.AddSynchroProcedure(c,nil,aux.NonTuner(nil),1)
	c:EnableReviveLimit()
	-- ①：自己·对方的主要阶段2才能发动。场上的表侧表示怪兽全部破坏，给与对方破坏的怪兽的原本等级合计×200伤害。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))  --"破坏"
	e1:SetCategory(CATEGORY_DESTROY+CATEGORY_DAMAGE)
	e1:SetType(EFFECT_TYPE_QUICK_O)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetRange(LOCATION_MZONE)
	e1:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_MAIN_END)
	e1:SetCountLimit(1,id)
	e1:SetCondition(s.decon)
	e1:SetTarget(s.detg)
	e1:SetOperation(s.deop)
	c:RegisterEffect(e1)
	-- ②：这张卡被战斗·效果破坏的场合，以自己墓地1只5星以下的机械族怪兽为对象才能发动。那只怪兽守备表示特殊召唤。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))  --"特殊召唤"
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e2:SetProperty(EFFECT_FLAG_DELAY+EFFECT_FLAG_CARD_TARGET)
	e2:SetCode(EVENT_DESTROYED)
	e2:SetCountLimit(1,id+o)
	e2:SetCondition(s.spcon)
	e2:SetTarget(s.sptg)
	e2:SetOperation(s.spop)
	c:RegisterEffect(e2)
end
-- 定义①效果的发动条件：当前阶段必须为主要阶段2
function s.decon(e,tp,eg,ep,ev,re,r,rp)
	-- 判断当前阶段是否为PHASE_MAIN2
	return Duel.GetCurrentPhase()==PHASE_MAIN2
end
-- 定义①效果的发动目标：检查场上存在表侧表示怪兽，并登记破坏与预估效果伤害的操作信息
function s.detg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查双方怪兽区是否存在至少1只表侧表示怪兽
	if chk==0 then return Duel.IsExistingMatchingCard(Card.IsFaceup,tp,LOCATION_MZONE,LOCATION_MZONE,1,nil) end
	-- 获取双方怪兽区所有表侧表示怪兽组成卡片组sg
	local sg=Duel.GetMatchingGroup(Card.IsFaceup,tp,LOCATION_MZONE,LOCATION_MZONE,nil)
	-- 登记当前连锁将破坏sg中全部表侧表示怪兽的操作信息
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,sg,sg:GetCount(),0,0)
	local dmg=sg:GetSum(Card.GetOriginalLevel)*200
	if dmg>0 then
		-- 若预估伤害dmg大于0，登记当前连锁将给予对方dmg点效果伤害的操作信息
		Duel.SetOperationInfo(0,CATEGORY_DAMAGE,nil,0,1-tp,dmg)
	end
end
-- 定义等级合计过滤函数：筛选原本卡种为怪兽或由自身效果特殊召唤的卡（用于区分普通怪兽与陷阱怪兽等计算原本等级）
function s.lvcalfilter(c)
	if c:GetOriginalType()&TYPE_MONSTER~=0 then return true end
	local se=c:GetSpecialSummonInfo(SUMMON_INFO_REASON_EFFECT)
	return se and se:GetHandler()==c
end
-- 定义①效果的结算处理：获取场上表侧表示怪兽全部破坏，并按实际破坏且符合lvcalfilter怪兽的原本等级合计×200给予对方伤害
function s.deop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取双方怪兽区当前的全部表侧表示怪兽组成卡片组sg
	local sg=Duel.GetMatchingGroup(Card.IsFaceup,tp,LOCATION_MZONE,LOCATION_MZONE,nil)
	if sg:GetCount()>0 then
		local cg=sg:Filter(s.lvcalfilter,nil)
		-- 以效果原因破坏sg中的怪兽，且实际破坏数量大于0时进入伤害结算
		if Duel.Destroy(sg,REASON_EFFECT)>0 then
			-- 从本次实际被破坏的卡片组与预筛选的cg交集中，计算原本等级之和ct
			local ct=(Duel.GetOperatedGroup()&cg):GetSum(Card.GetOriginalLevel)
			-- 给予对方ct×200点效果伤害
			Duel.Damage(1-tp,ct*200,REASON_EFFECT)
		end
	end
end
-- 定义②效果的发动条件：自身因效果或战斗被破坏
function s.spcon(e,tp,eg,ep,ev,re,r,rp)
	return bit.band(r,REASON_EFFECT+REASON_BATTLE)~=0
end
-- 定义②效果的苏生对象过滤函数：筛选5星以下的机械族怪兽且能以表侧守备表示特殊召唤
function s.spfilter(c,e,tp)
	return c:IsLevelBelow(5) and c:IsRace(RACE_MACHINE)
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP_DEFENSE)
end
-- 定义②效果的发动目标：校验转移对象合法性，并检查自己怪兽区空位与自己墓地是否存在符合条件的怪兽
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 对象转移校验if chkc then缺少chkc:IsControler(tp)单侧控制者限定，与下方仅查自己墓地(LOCATION_GRAVE,0)的Duel.IsExistingTarget不一致。【说明 / YGO304】当前OCG尚无非场上（墓地）转对象卡，属防御性修正而非现行实Bug；规范写法应补加chkc:IsControler(tp)。
	if chkc then return chkc:IsLocation(LOCATION_GRAVE) and s.spfilter(chkc,e,tp) end
	-- 检查自己怪兽区是否有至少1个可用空位
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 检查自己墓地是否存在至少1只可成为对象且满足spfilter的怪兽
		and Duel.IsExistingTarget(s.spfilter,tp,LOCATION_GRAVE,0,1,nil,e,tp) end
	-- 提示玩家选择要特殊召唤的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让玩家从自己墓地选择1只满足spfilter的怪兽作为对象
	local g=Duel.SelectTarget(tp,s.spfilter,tp,LOCATION_GRAVE,0,1,1,nil,e,tp)
	-- 登记当前连锁将特殊召唤所选对象怪兽g的操作信息
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,g,1,0,0)
end
-- 定义②效果的结算处理：若对象仍与连锁关联且不受王家长眠之谷影响，则将其表侧守备表示特殊召唤
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁的唯一对象怪兽tc
	local tc=Duel.GetFirstTarget()
	-- 校验对象tc仍与本连锁关联且满足王家长眠之谷过滤
	if tc:IsRelateToChain() and aux.NecroValleyFilter()(tc) then
		-- 将tc以表侧守备表示特殊召唤到自己场上
		Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP_DEFENSE)
	end
end
