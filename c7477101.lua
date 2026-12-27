--時空の七皇
-- 效果：
-- 这个卡名的卡在1回合只能发动1张。
-- ①：把额外卡组1只「No.101」～「No.107」其中任意种的「No.」超量怪兽给对方观看才能发动。种族或属性和给人观看的怪兽相同而持有和那只怪兽的阶级相同数值的等级的1只怪兽从卡组加入手卡。那之后，选自己1张手卡回到卡组最上面。这张卡的发动后，直到回合结束时自己不是超量怪兽不能从额外卡组特殊召唤。
local s,id,o=GetID()
-- 卡片初始化：注册通常魔法卡的发动效果e1，设置回卡组/加手/检索分类及每回合只能发动1张的誓约限制。
function s.initial_effect(c)
	-- 这个卡名的卡在1回合只能发动1张。①：把额外卡组1只「No.101」～「No.107」其中任意种的「No.」超量怪兽给对方观看才能发动。种族或属性和给人观看的怪兽相同而持有和那只怪兽的阶级相同数值的等级的1只怪兽从卡组加入手卡。那之后，选自己1张手卡回到卡组最上面。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_TODECK+CATEGORY_TOHAND+CATEGORY_SEARCH)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,id+EFFECT_COUNT_CODE_OATH)
	e1:SetTarget(s.thtg)
	e1:SetOperation(s.thop)
	c:RegisterEffect(e1)
end
-- 展示怪兽过滤函数：检查额外卡组中是否为未公开的「No.101」～「No.107」的「No.」超量怪兽，且卡组存在与其对应的可检索怪兽。
function s.thfilter1(c,tp)
	-- 获取该卡的「No.」数字编号。
	local no=aux.GetXyzNumber(c)
	return no and no>=101 and no<=107 and c:IsSetCard(0x48) and c:IsType(TYPE_XYZ) and not c:IsPublic()
		-- 检查自己卡组是否存在种族或属性与该超量怪兽相同、且等级等于其阶级的怪兽可加入手卡。
		and Duel.IsExistingMatchingCard(s.thfilter2,tp,LOCATION_DECK,0,1,nil,c:GetAttribute(),c:GetRace(),c:GetRank())
end
-- 检索怪兽过滤函数：种族或属性匹配、等级等于所展示怪兽阶级，且可以加入手卡。
function s.thfilter2(c,att,race,rk)
	return (c:IsRace(race) or c:IsAttribute(att)) and c:IsLevel(rk)
		and c:IsAbleToHand()
end
-- 发动Target函数：检查额外卡组是否有可展示怪兽，选择1只展示给对方确认并记录其属性、种族、阶级，最后声明加手与回卡组操作信息。
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己额外卡组是否存在至少1只满足展示及检索条件的「No.」超量怪兽。
	if chk==0 then return Duel.IsExistingMatchingCard(s.thfilter1,tp,LOCATION_EXTRA,0,1,nil,tp) end
	-- 提示玩家选择给对方确认的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_CONFIRM)  --"请选择给对方确认的卡"
	-- 从自己额外卡组选择1只满足条件的「No.」超量怪兽。
	local g=Duel.SelectMatchingCard(tp,s.thfilter1,tp,LOCATION_EXTRA,0,1,1,nil,tp)
	local tc=g:GetFirst()
	-- 将选中的超量怪兽展示给对方确认。
	Duel.ConfirmCards(1-tp,tc)
	e:SetLabel(tc:GetAttribute(),tc:GetRace(),tc:GetRank())
	-- 声明本效果处理涉及将自己1张手卡放回卡组的操作信息。
	Duel.SetOperationInfo(0,CATEGORY_TODECK,nil,1,tp,LOCATION_HAND)
	-- 声明本效果处理涉及从自己卡组将1张卡加入手卡的操作信息。
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
-- 效果处理函数：按记录的属性/种族/阶级从卡组检索1只怪兽加入手卡并展示，洗切卡组和手卡后选1张手卡回到卡组最上面，最后注册本回合额外的特召限制。【脚本缺陷】注册自肃前缺少e:IsHasType(EFFECT_TYPE_ACTIVATE)守卫，见ID 26。
function s.thop(e,tp,eg,ep,ev,re,r,rp)
	local att,race,rk=e:GetLabel()
	-- 提示玩家选择要加入手牌的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
	-- 从自己卡组选择1只符合之前展示怪兽对应条件的怪兽。
	local g=Duel.SelectMatchingCard(tp,s.thfilter2,tp,LOCATION_DECK,0,1,1,nil,att,race,rk)
	local tc2=g:GetFirst()
	-- 若存在目标怪兽且成功加入自己手卡，则继续处理后续放回卡组顶的操作。
	if tc2 and Duel.SendtoHand(tc2,nil,REASON_EFFECT)~=0 and tc2:IsLocation(LOCATION_HAND) then
		-- 向对方公开刚刚从卡组检索加入手卡的怪兽。
		Duel.ConfirmCards(1-tp,tc2)
		-- 提示玩家选择要返回卡组的卡。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)  --"请选择要返回卡组的卡"
		-- 让玩家从自己当前手卡中选择1张准备回到卡组最上面的卡。
		local dg=Duel.GetFieldGroup(tp,LOCATION_HAND,0):Select(tp,1,1,nil)
		-- 洗切自己的卡组。
		Duel.ShuffleDeck(tp)
		-- 洗切自己的手卡。
		Duel.ShuffleHand(tp)
		if dg:GetCount()>0 then
			-- 中断效果处理，使之后的放回卡组顶与前面的检索视为不同时处理。
			Duel.BreakEffect()
			-- 将选中的1张手卡放回到自己卡组的最上面。
			Duel.SendtoDeck(dg,nil,SEQ_DECKTOP,REASON_EFFECT)
		end
	end
	-- 这张卡的发动后，直到回合结束时自己不是超量怪兽不能从额外卡组特殊召唤。【脚本缺陷】缺少e:IsHasType(EFFECT_TYPE_ACTIVATE)守卫，被复制效果时会错误施加此自肃。
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e1:SetTargetRange(1,0)
	e1:SetTarget(s.splimit)
	e1:SetReset(RESET_PHASE+PHASE_END)
	-- 【真实脚本缺陷/YGO393】向自己玩家注册直到回合结束时的额外特召限制。卡文明文「这张卡的发动后，直到回合结束时…」，但此处未加 `if not e:IsHasType(EFFECT_TYPE_ACTIVATE) then return end` 守卫；当本卡效果被其他卡复制发动（并非这张卡本身的发动）时，会错误地给玩家施加超量自肃，违背官方FAQ（fid=13398/22173）。正确思路：在创建/注册自肃效果前补充该守卫判断。
	Duel.RegisterEffect(e1,tp)
end
-- 特召限制过滤条件：若待特召的卡位于额外卡组且不是超量怪兽，则禁止特殊召唤。
function s.splimit(e,c)
	return not c:IsType(TYPE_XYZ) and c:IsLocation(LOCATION_EXTRA)
end
