--深淵の獣ルベリオン
-- 效果：
-- 这张卡不能通常召唤。「深渊之兽 赫界龙」1回合1次在把自己场上1只6星以上的龙族·暗属性怪兽解放的场合才能从手卡·墓地特殊召唤。这个卡名的①②的效果1回合各能使用1次。
-- ①：把这张卡从手卡送去墓地才能发动。从卡组把「深渊之兽 赫界龙」以外的1只「深渊之兽」怪兽加入手卡。
-- ②：自己主要阶段才能发动。从卡组把1张「烙印」永续魔法·永续陷阱卡在自己场上表侧表示放置。
local s,id,o=GetID()
-- 初始化卡片效果：设置特殊召唤怪兽限制（EnableReviveLimit）与固有特召条件e0/手续e1，以及①效果e2（手卡堆墓检索深渊之兽）和②效果e3（从卡组表侧放置烙印永续魔陷）
function s.initial_effect(c)
	c:EnableReviveLimit()
	-- 这张卡不能通常召唤。
	local e0=Effect.CreateEffect(c)
	e0:SetType(EFFECT_TYPE_SINGLE)
	e0:SetCode(EFFECT_SPSUMMON_CONDITION)
	e0:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	c:RegisterEffect(e0)
	-- 「深渊之兽 赫界龙」1回合1次在把自己场上1只6星以上的龙族·暗属性怪兽解放的场合才能从手卡·墓地特殊召唤。（脚本缺陷/YGO313：e1缺少EFFECT_FLAG_CANNOT_DISABLE，见id=4）
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_SPSUMMON_PROC)
	-- 【真实脚本缺陷/YGO313】带EnableReviveLimit的固有特殊召唤手续e1（EFFECT_SPSUMMON_PROC）仅设置了EFFECT_FLAG_UNCOPYABLE，缺少EFFECT_FLAG_CANNOT_DISABLE；经核实ocgcore的card.cpp第2531-2532行card::set_special_summon_status，引擎要求EFFECT_SPSUMMON_PROC同时带有这两个标志才会将其视为非效果特召（清空spsummon.reason_effect），缺失该标志会导致引擎误将其判定为带reason_effect的效果相关特召并可能受无效化检查影响；正确写法应为`e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)`
	e1:SetProperty(EFFECT_FLAG_UNCOPYABLE)
	e1:SetRange(LOCATION_HAND+LOCATION_GRAVE)
	e1:SetCountLimit(1,id+EFFECT_COUNT_CODE_OATH)
	e1:SetCondition(s.spcon)
	e1:SetTarget(s.sptg)
	e1:SetOperation(s.spop)
	c:RegisterEffect(e1)
	-- ①：把这张卡从手卡送去墓地才能发动。从卡组把「深渊之兽 赫界龙」以外的1只「深渊之兽」怪兽加入手卡。（这个卡名的①的效果1回合只能使用1次）
	local e2=Effect.CreateEffect(c)
	e2:SetCategory(CATEGORY_SEARCH+CATEGORY_TOHAND)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_HAND)
	e2:SetCountLimit(1,id+o)
	e2:SetCost(s.thcost)
	e2:SetTarget(s.thtg)
	e2:SetOperation(s.thop)
	c:RegisterEffect(e2)
	-- ②：自己主要阶段才能发动。从卡组把1张「烙印」永续魔法·永续陷阱卡在自己场上表侧表示放置。（这个卡名的②的效果1回合只能使用1次）
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_IGNITION)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCountLimit(1,id+o*2)
	e3:SetTarget(s.target)
	e3:SetOperation(s.operation)
	c:RegisterEffect(e3)
end
-- 筛选可解放作为特召手续的6星以上暗属性·龙族怪兽，并确认解放后自己怪兽区有空位
function s.cfilter(c,tp)
	return c:IsLevelAbove(6) and c:IsAttribute(ATTRIBUTE_DARK) and c:IsRace(RACE_DRAGON)
		-- 确认解放该怪兽c后，自己主要怪兽区仍有至少1个空位可供特召
		and Duel.GetMZoneCount(tp,c)>0
end
-- 固有特召手续的发动条件检查：判断自己场上是否存在可作为特召手续解放的6星以上暗属性·龙族怪兽
function s.spcon(e,c)
	if c==nil then return true end
	local tp=c:GetControler()
	-- 检查自己场上（use_hand=false）是否存在至少1只满足cfilter的可解放怪兽（理由REASON_SPSUMMON）
	return Duel.CheckReleaseGroupEx(tp,s.cfilter,1,REASON_SPSUMMON,false,nil,tp)
end
-- 固有特召手续的选择函数：让玩家选择1只符合条件的怪兽并暂存到e:SetLabelObject
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk,c)
	-- 获取自己场上可用于特召手续解放（REASON_SPSUMMON）的怪兽组并按cfilter筛选
	local g=Duel.GetReleaseGroup(tp,false,REASON_SPSUMMON):Filter(s.cfilter,nil,tp)
	-- 向自己弹出提示「请选择要解放的卡」
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RELEASE)  --"请选择要解放的卡"
	local tc=g:SelectUnselect(nil,tp,false,true,1,1)
	if tc then
		e:SetLabelObject(tc)
		return true
	else return false end
end
-- 固有特召手续的执行函数：解放之前选中的怪兽
function s.spop(e,tp,eg,ep,ev,re,r,rp,c)
	local g=e:GetLabelObject()
	-- 将暂存在LabelObject中的怪兽以特殊召唤手续（REASON_SPSUMMON）解放
	Duel.Release(g,REASON_SPSUMMON)
end
-- ①效果的发动代价函数：检查并将手卡中的本卡自身送去墓地
function s.thcost(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return c:IsAbleToGraveAsCost() end
	-- 将手卡中的本卡自身作为发动代价（REASON_COST）送去墓地
	Duel.SendtoGrave(c,REASON_COST)
end
-- 筛选卡组中「深渊之兽 赫界龙」以外的可加入手卡的「深渊之兽」怪兽（0x188）
function s.filter(c)
	return c:IsType(TYPE_MONSTER) and c:IsSetCard(0x188) and c:IsAbleToHand() and not c:IsCode(id)
end
-- ①效果的目标校验函数：检查卡组中是否存在可检索的「深渊之兽」怪兽并登记操作信息
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己卡组中是否存在至少1只满足条件的「深渊之兽」怪兽
	if chk==0 then return Duel.IsExistingMatchingCard(s.filter,tp,LOCATION_DECK,0,1,nil) end
	-- 设置操作信息：预计从自己卡组把1张卡加入手卡（CATEGORY_TOHAND）
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
-- ①效果的处理函数：从卡组选择1只满足条件的「深渊之兽」怪兽加入手卡并向对方展示确认
function s.thop(e,tp,eg,ep,ev,re,r,rp)
	-- 向自己弹出提示「请选择要加入手牌的卡」
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
	-- 从自己卡组选择1只满足条件的「深渊之兽」怪兽
	local g=Duel.SelectMatchingCard(tp,s.filter,tp,LOCATION_DECK,0,1,1,nil)
	if #g>0 then
		-- 将选中的怪兽以效果（REASON_EFFECT）加入手卡
		Duel.SendtoHand(g,nil,REASON_EFFECT)
		-- 向对方玩家（1-tp）展示确认加入手卡的卡
		Duel.ConfirmCards(1-tp,g)
	end
end
-- 筛选卡组中可表侧表示放置到自己场上的「烙印」（0x15d）永续魔法·永续陷阱卡（排除被禁止与场上同名唯一限制冲突的卡）
function s.pfilter(c,tp)
	return c:IsType(TYPE_CONTINUOUS) and c:IsSetCard(0x15d)
		and not c:IsForbidden() and c:CheckUniqueOnField(tp)
end
-- ②效果的目标校验函数：检查自己魔陷区有空位且卡组存在符合条件的「烙印」永续魔陷
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己魔法与陷阱区域（LOCATION_SZONE）是否至少有1个空位
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_SZONE)>0
		-- 同时检查自己卡组中是否存在至少1张满足pfilter的「烙印」永续魔陷
		and Duel.IsExistingMatchingCard(s.pfilter,tp,LOCATION_DECK,0,1,nil,tp) end
end
-- ②效果的处理函数：从卡组选择1张「烙印」永续魔陷表侧表示放置到自己场上
function s.operation(e,tp,eg,ep,ev,re,r,rp)
	-- 若自己魔法与陷阱区域已无空位则中止处理
	if Duel.GetLocationCount(tp,LOCATION_SZONE)<=0 then return end
	-- 向自己弹出提示「请选择要放置到场上的卡」
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOFIELD)  --"请选择要放置到场上的卡"
	-- 从自己卡组选择1张满足pfilter的「烙印」永续魔陷
	local tc=Duel.SelectMatchingCard(tp,s.pfilter,tp,LOCATION_DECK,0,1,1,nil,tp):GetFirst()
	-- 将选中的卡片以表侧表示（POS_FACEUP）直接放置到自己魔陷区并立刻适用其效果（enable=true）
	if tc then Duel.MoveToField(tc,tp,tp,LOCATION_SZONE,POS_FACEUP,true) end
end
