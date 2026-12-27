--異界共鳴－シンクロ・フュージョン
--not fully implemented
-- 效果：
-- （注：暂时无法正常使用）
-- 
-- 这个卡名的卡在1回合只能发动1张，这张卡发动的回合，自己不是融合·同调怪兽不能从额外卡组特殊召唤。
-- ①：把自己场上的表侧表示的调整和调整以外的怪兽各1只送去墓地才能发动。以下怪兽各1只从额外卡组特殊召唤。
-- ●墓地的那2只怪兽为素材可以同调召唤的同调怪兽
-- ●墓地的那2只怪兽为素材可以融合召唤的融合怪兽
local s,id,o=GetID()
-- 卡片初始化：注册发动效果e1，并设置名为id的自定义活动计数器以追踪本回合是否从额外卡组特召过非融合·同调怪兽（注意脚本顶部标注not fully implemented，暂无法正常使用）。
function s.initial_effect(c)
	-- 这个卡名的卡在1回合只能发动1张。①：把自己场上的表侧表示的调整和调整以外的怪兽各1只送去墓地才能发动。以下怪兽各1只从额外卡组特殊召唤。●墓地的那2只怪兽为素材可以同调召唤的同调怪兽 ●墓地的那2只怪兽为素材可以融合召唤的融合怪兽
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,id+EFFECT_COUNT_CODE_OATH)
	e1:SetCost(s.cost)
	e1:SetTarget(s.target)
	e1:SetOperation(s.activate)
	c:RegisterEffect(e1)
	-- 注册自定义活动计数器：本回合追踪自己特殊召唤的怪兽，若不满足s.rfilter则计数。【低风险提示/YGO346】s.rfilter直接判定c:IsType(TYPE_FUSION+TYPE_SYNCHRO)而未校验c:IsFaceup()；通常融合·同调怪兽不会从额外卡组里侧特召，但按里侧怪兽不具备公开信息的裁定建议补充c:IsFaceup()以增强严谨性。
	Duel.AddCustomActivityCounter(id,ACTIVITY_SPSUMMON,s.rfilter)
end
-- 计数器过滤函数：放行非从额外卡组特殊召唤的怪兽，或属于融合·同调种类的怪兽。【低风险提示/YGO346】正向类型判定未校验c:IsFaceup()，若遭遇里侧特召的额外卡组怪兽可能存在判定隐患。
function s.rfilter(c)
	return not c:IsSummonLocation(LOCATION_EXTRA) or c:IsType(TYPE_FUSION+TYPE_SYNCHRO)
end
-- 代价怪兽过滤函数：检查卡片是否表侧表示且可以作为代价送去墓地。
function s.cfilter(c)
	return c:IsFaceup() and c:IsAbleToGraveAsCost()
end
-- 额外卡组特召候选过滤函数：检查卡片是否为融合或同调怪兽，且能被本效果正常特殊召唤。
function s.filter(c,e,tp)
	return c:IsType(TYPE_FUSION+TYPE_SYNCHRO) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- 非调整怪兽过滤函数：判断卡片是否不属于调整怪兽。
function s.xfilter(c)
	return not c:IsType(TYPE_TUNER)
end
-- 2卡组合检查函数前半段：确认组合中恰有调整与非调整各1只，且两卡离场后融合/同调共用额外卡组特召空位数大于1。
function s.chk(g,e,tp)
	if not (g:IsExists(Card.IsType,1,nil,TYPE_TUNER) and g:IsExists(s.xfilter,1,nil)
		-- 计算假设所选2只怪兽离场后，融合怪兽可从额外卡组特殊召唤的可用空位数。
		and Duel.GetLocationCountFromEx(tp,tp,g,TYPE_FUSION)
		-- 与同调怪兽可用空位数做按位与运算并判断是否大于1（确认可同时从额外卡组特召2只）。
		&Duel.GetLocationCountFromEx(tp,tp,g,TYPE_SYNCHRO)>1) then return false end
	-- 获取自己额外卡组中所有可被本效果特殊召唤的融合·同调怪兽集合。
	local sg=Duel.GetMatchingGroup(s.filter,tp,LOCATION_EXTRA,0,nil,e,tp)
	return sg:IsExists(Card.CheckFusionMaterial,1,nil,g)
		and sg:IsExists(Card.IsSynchroSummonable,1,nil,nil,g)
end
-- 发动代价前半段：获取自己场上符合条件的表侧怪兽，检查是否存在可满足s.chk的2只组合，且本回合未进行过额外卡组非融合·同调怪兽的特召。
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 获取自己怪兽区所有表侧表示且可作为代价送去墓地的怪兽。
	local mg=Duel.GetMatchingGroup(s.cfilter,tp,LOCATION_MZONE,0,nil)
	if chk==0 then return mg:CheckSubGroup(s.chk,2,2,e,tp)
		-- 检查本回合是否未违反「不是融合·同调怪兽不能从额外卡组特殊召唤」的誓约计数限制。
		and Duel.GetCustomActivityCount(id,tp,ACTIVITY_SPSUMMON)==0 end
	-- 提示玩家选择要作为代价送去墓地的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
	local g=mg:SelectSubGroup(tp,s.chk,false,2,2,e,tp)
	-- 将所选2只怪兽作为发动代价送去墓地。
	Duel.SendtoGrave(g,REASON_COST)
	g:KeepAlive()
	e:SetLabelObject(g)
	-- 这张卡发动的回合，自己不是融合·同调怪兽不能从额外卡组特殊召唤。
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
	e1:SetProperty(EFFECT_FLAG_OATH+EFFECT_FLAG_PLAYER_TARGET)
	e1:SetTargetRange(1,0)
	e1:SetTarget(s.limit)
	e1:SetReset(RESET_PHASE+PHASE_END)
	-- 向自己玩家注册本回合生效的誓约效果（带EFFECT_FLAG_OATH），限制不能从额外卡组特召融合·同调以外的怪兽。
	Duel.RegisterEffect(e1,tp)
end
-- 誓约限制过滤条件：若待特召的卡在额外卡组且不是融合或同调怪兽，则禁止特殊召唤。
function s.limit(e,c)
	return c:IsLocation(LOCATION_EXTRA) and not c:IsType(TYPE_FUSION+TYPE_SYNCHRO)
end
-- 发动Target函数：检查是否已支付代价且未受「青眼精灵龙」禁止同时特召2只以上怪兽的影响，随后将代价送墓的2只怪兽设为连锁对象并声明特召操作信息。
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检测【青眼精灵龙】(59822133)的怪兽效果是否生效中。禁止双方同时特殊召唤2只以上怪兽
	if chk==0 then return e:IsCostChecked() and not Duel.IsPlayerAffectedByEffect(tp,59822133) end
	local g=e:GetLabelObject()
	-- 将保存的代价送墓2只怪兽设为本连锁的广义对象（以便效果处理时确认其仍在墓地且与连锁保持联系）。
	Duel.SetTargetCard(g)
	g:DeleteGroup()
	-- 声明本效果处理涉及从自己额外卡组特殊召唤2只怪兽的操作信息。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,2,tp,LOCATION_EXTRA)
end
-- 效果处理前半段：获取仍与连锁保持联系的墓地素材卡，若不足2只、额外卡组特召空位不足2个或受「青眼精灵龙」影响则中止处理。
function s.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 获取发动时送去墓地且仍与本连锁保持联系的卡片组。
	local mg=Duel.GetTargetsRelateToChain()
	-- 检查联系中的墓地素材是否至少2只，以及当前融合·同调可用额外特召空位按位与是否小于2。
	if #mg<2 or Duel.GetLocationCountFromEx(tp,tp,nil,TYPE_FUSION)&Duel.GetLocationCountFromEx(tp,tp,nil,TYPE_SYNCHRO)<2
		-- 检测【青眼精灵龙】(59822133)的怪兽效果是否生效中。禁止双方同时特殊召唤2只以上怪兽
		or Duel.IsPlayerAffectedByEffect(tp,59822133) then return end
	-- 重新获取自己额外卡组中所有可被本效果特殊召唤的融合·同调怪兽集合。
	local g=Duel.GetMatchingGroup(s.filter,tp,LOCATION_EXTRA,0,nil,e,tp)
	-- 提示玩家选择要特殊召唤的融合怪兽。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	local fg=g:FilterSelect(tp,Card.CheckFusionMaterial,1,1,nil,mg)
	-- 提示玩家选择要特殊召唤的同调怪兽。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	local sg=g:FilterSelect(tp,Card.IsSynchroSummonable,1,1,fg,nil,mg)
	if #fg>0 and #sg>0 then
		-- 将选中的1只融合怪兽和1只同调怪兽同时以表侧表示从额外卡组特殊召唤到自己场上。
		Duel.SpecialSummon(fg+sg,0,tp,tp,false,false,POS_FACEUP)
	end
end
