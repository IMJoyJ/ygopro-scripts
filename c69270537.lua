--コンタクト・アウト
-- 效果：
-- 自己场上表侧表示存在的1只名字带有「新宇」的融合怪兽回到融合卡组。若回到融合卡组的怪兽记述的一组融合素材怪兽在自己卡组齐集，可以再把这一组在自己场上特殊召唤。
function c69270537.initial_effect(c)
	-- 自己场上表侧表示存在的1只名字带有「新宇」的融合怪兽回到融合卡组。若回到融合卡组的怪兽记述的一组融合素材怪兽在自己卡组齐集，可以再把这一组在自己场上特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_TODECK+CATEGORY_SPECIAL_SUMMON)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetTarget(c69270537.target)
	e1:SetOperation(c69270537.activate)
	c:RegisterEffect(e1)
end
-- 返回额外卡组的对象筛选函数：表侧表示、字段为「新宇」、融合怪兽且可以返回额外卡组
function c69270537.tdfilter(c)
	return c:IsFaceup() and c:IsSetCard(0x9) and c:IsType(TYPE_FUSION) and c:IsAbleToExtra()
end
-- 发动时目标检查与取对象处理：检查并选择自己怪兽区域1只满足tdfilter的怪兽作为对象，设置返回卡组的操作信息
function c69270537.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp) and c69270537.tdfilter(chkc) end
	-- 检查自己怪兽区域是否存在至少1只可成为对象的「新宇」融合怪兽
	if chk==0 then return Duel.IsExistingTarget(c69270537.tdfilter,tp,LOCATION_MZONE,0,1,nil) end
	-- 向自己发送选择提示：请选择要返回卡组的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)  --"请选择要返回卡组的卡"
	-- 选择自己怪兽区域1只满足tdfilter的怪兽作为对象
	local g=Duel.SelectTarget(tp,c69270537.tdfilter,tp,LOCATION_MZONE,0,1,1,nil)
	-- 设置当前连锁将对象卡返回卡组（额外卡组）的操作信息
	Duel.SetOperationInfo(0,CATEGORY_TODECK,g,1,0,0)
end
-- 卡组特殊召唤筛选函数：卡号被记述在该融合怪兽的融合素材列表中，且可以被此效果特殊召唤
function c69270537.spfilter(c,e,tp,fc)
	-- 检查卡片卡号是否在融合怪兽fc的记述素材列表中，且可被此效果特殊召唤
	return aux.IsMaterialListCode(fc,c:GetCode()) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- 额外融合素材组合检查函数：确认自己可用怪兽区空位不少于素材数量，且在特召2只以上时未受青眼精灵龙等禁止同时特召2只以上的效果影响
function c69270537.fcheck(sp)
	return function(tp,g,c)
		local ct=g:GetCount()
		-- 检测【青眼精灵龙】(59822133)的怪兽效果是否生效中。禁止双方同时特殊召唤2只以上怪兽
		return Duel.GetMZoneCount(sp)>=ct and not (ct>1 and Duel.IsPlayerAffectedByEffect(tp,59822133))
	end
end
-- 效果处理：将对象的「新宇」融合怪兽返回额外卡组；成功后若卡组齐集其记述的一组融合素材且自己选择适用，则中断效果后特殊召唤该组素材
function c69270537.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 获取本次连锁发动时指定的唯一对象怪兽
	local tc=Duel.GetFirstTarget()
	-- 检查对象卡与效果有联系且仍为表侧表示，将其返回额外卡组并确认成功
	if tc:IsRelateToEffect(e) and tc:IsFaceup() and Duel.SendtoDeck(tc,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)~=0
		and tc:IsLocation(LOCATION_EXTRA) then
		-- 临时设置aux.FCheckAdditional为fcheck(tp)，以限制素材组合满足怪兽区空位和同时特召限制
		aux.FCheckAdditional=c69270537.fcheck(tp)
		-- 获取自己卡组中所有满足spfilter条件的融合素材怪兽组
		local sg=Duel.GetMatchingGroup(c69270537.spfilter,tp,LOCATION_DECK,0,nil,e,tp,tc)
		-- 检查卡组中是否齐集一组满足条件的融合素材，若齐集则询问自己是否要特殊召唤
		if tc:CheckFusionMaterial(sg,nil,PLAYER_NONE,true) and Duel.SelectYesNo(tp,aux.Stringid(69270537,0)) then  --"是否要特殊召唤一组融合素材？"
			-- 中断当前效果处理（使返回额外卡组与特殊召唤素材视为不同时发生）
			Duel.BreakEffect()
			-- 从自己卡组的候选素材组中选择一组该融合怪兽记述的融合素材怪兽
			local mats=Duel.SelectFusionMaterial(tp,tc,sg)
			-- [脚本缺陷/YGO266] 此处从卡组特殊召唤融合素材怪兽，但 e1:SetCategory 未包含 CATEGORY_DECKDES，且 target 中仅设置了 CATEGORY_TODECK 的 SetOperationInfo，未标注从 LOCATION_DECK 特殊召唤（缺少 SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_DECK)）。实际影响：会导致《灰流丽》等检测包含从卡组特殊召唤的效果无法正确连锁。正确思路：在 target 中补充从 LOCATION_DECK 特殊召唤的操作信息并按需补充 CATEGORY_DECKDES。
			Duel.SpecialSummon(mats,0,tp,tp,false,false,POS_FACEUP)
		end
		-- 清除临时的aux.FCheckAdditional回调函数，避免影响后续其他融合素材判定
		aux.FCheckAdditional=nil
	end
end
