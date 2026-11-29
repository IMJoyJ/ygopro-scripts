--六花のくろひめ
local s,id,o=GetID()
-- 初始化卡片，注册手卡·墓地特殊召唤效果e1与解放召唤卡组「六花」怪兽效果e2
function s.initial_effect(c)
	-- 这个卡名的①②的效果1回合各能使用1次。①：自己场上的怪兽不存在的场合或者只有植物族怪兽的场合才能发动。这张卡从手卡·墓地特殊召唤。这个效果特殊召唤的这张卡从场上离开的场合除外。这个效果的发动后，直到回合结束时自己不是植物族怪兽不能特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_HAND+LOCATION_GRAVE)
	e1:SetCountLimit(1,id)
	e1:SetCondition(s.spcon)
	e1:SetTarget(s.sptg)
	e1:SetOperation(s.spop)
	c:RegisterEffect(e1)
	-- ②：把自己手卡·场上1只植物族怪兽解放才能发动。从卡组把1只这个卡名以外的「六花」怪兽特殊召唤。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1,id+o)
	e2:SetCost(s.spcost2)
	e2:SetTarget(s.sptg2)
	e2:SetOperation(s.spop2)
	c:RegisterEffect(e2)
end
-- 过滤非植物族或里侧表示的怪兽
function s.mcfilter(c)
	return c:IsFacedown() or not c:IsRace(RACE_PLANT)
end
-- 效果①的发动条件函数：检查自己场上是否不存在里侧表示怪兽或非植物族怪兽
function s.spcon(e,tp,eg,ep,ev,re,r,rp)
	-- 确认自己怪兽区不存在满足mcfilter条件的怪兽（即无怪兽或全为表侧植物族）
	return not Duel.IsExistingMatchingCard(s.mcfilter,tp,LOCATION_MZONE,0,1,nil)
end
-- 效果①的目标函数：检查怪兽区空位以及这张卡能否被特殊召唤
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己怪兽区是否至少有1个空位
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,false,false) end
	-- 设置特殊召唤这张卡的操作信息
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
end
-- 效果①的处理函数：从手卡·墓地特殊召唤自身并附加离场除外，同时限制本回合只能特殊召唤植物族怪兽
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 检查自身是否与连锁保持联系且不受王家长眠之谷影响，并尝试在自己场上表侧表示特殊召唤
	if c:IsRelateToChain() and aux.NecroValleyFilter()(c) and Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)~=0 then
		-- 这个效果特殊召唤的这张卡从场上离开的场合除外。
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_LEAVE_FIELD_REDIRECT)
		e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e1:SetReset(RESET_EVENT+RESETS_REDIRECT)
		e1:SetValue(LOCATION_REMOVED)
		c:RegisterEffect(e1,true)
	end
	-- 这个效果的发动后，直到回合结束时自己不是植物族怪兽不能特殊召唤。
	local e2=Effect.CreateEffect(e:GetHandler())
	e2:SetType(EFFECT_TYPE_FIELD)
	e2:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e2:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
	e2:SetReset(RESET_PHASE+PHASE_END)
	e2:SetTargetRange(1,0)
	e2:SetTarget(s.splimit)
	-- 为玩家tp注册持续至回合结束的特殊召唤种族限制效果e2
	Duel.RegisterEffect(e2,tp)
end
-- 特殊召唤限制目标函数：禁止特殊召唤非植物族的怪兽
function s.splimit(e,c,sump,sumtype,sumpos,targetp,se)
	return not c:IsRace(RACE_PLANT)
end
-- 过滤可作为效果②代价解放的怪兽：己方手卡·场上的植物族怪兽（或受六花来来影响的对方表侧怪兽），且解放后留有怪兽区空位并可从卡组特召目标
function s.cfilter(c,e,tp)
	return (c:IsControler(tp) or c:IsFaceup())
		and (c:IsRace(RACE_PLANT) or c:IsHasEffect(76869711,tp) and c:IsControler(1-tp))
		-- 检查将该怪兽解放后自己怪兽区是否至少有1个可用空位
		and Duel.GetMZoneCount(tp,c)>0
		-- 检查卡组中是否存在除该卡外可特殊召唤的同名卡以外「六花」怪兽
		and Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_DECK,0,1,c,e,tp)
end
-- 过滤可从卡组特殊召唤的、除自身同名卡以外的「六花」怪兽
function s.spfilter(c,e,tp)
	return not c:IsCode(id) and c:IsSetCard(0x141) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- 效果②的代价函数：从手卡·场上选择1只满足条件的怪兽解放
function s.spcost2(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查是否存在可作为代价解放的满足条件的怪兽
	if chk==0 then return Duel.CheckReleaseGroupEx(tp,s.cfilter,1,REASON_COST,true,nil,e,tp) end
	-- 从手卡·场上选择1只满足条件的怪兽用于解放
	local g=Duel.SelectReleaseGroupEx(tp,s.cfilter,1,1,REASON_COST,true,nil,e,tp)
	-- 将选择的怪兽作为代价解放
	Duel.Release(g,REASON_COST)
end
-- 效果②的目标函数：检查卡组中是否存在可特殊召唤的满足条件的「六花」怪兽
function s.sptg2(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己卡组是否存在可特殊召唤的除自身卡名外的「六花」怪兽
	if chk==0 then return Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_DECK,0,1,nil,e,tp) end
	-- 设置从卡组特殊召唤1只怪兽的操作信息
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_DECK)
end
-- 效果②的处理函数：从卡组选择1只满足条件的「六花」怪兽表侧表示特殊召唤
function s.spop2(e,tp,eg,ep,ev,re,r,rp)
	-- 检查自己怪兽区是否有空位，若无则中止处理
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	-- 发送选择提示，提示玩家选择要特殊召唤的怪兽
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 从自己卡组选择1只满足spfilter条件的「六花」怪兽
	local g=Duel.SelectMatchingCard(tp,s.spfilter,tp,LOCATION_DECK,0,1,1,nil,e,tp)
	local tc=g:GetFirst()
	if tc then
		-- 将选中的「六花」怪兽在自己场上表侧表示特殊召唤
		Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)
	end
end
