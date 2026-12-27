--クリティウスの牙
-- 效果：
-- 这张卡的卡名在规则上也当作「传说之龙 克里底亚」使用。「克里底亚之牙」在1回合只能发动1张。
-- ①：「克里底亚之牙」的效果才能特殊召唤的融合怪兽卡记述的1张陷阱卡从自己的手卡·场上送去墓地（那张卡在场上盖放的场合，翻开确认）。那之后，把那1只融合怪兽从额外卡组特殊召唤。
function c11082056.initial_effect(c)
	-- 「克里底亚之牙」在1回合只能发动1张。①：「克里底亚之牙」的效果才能特殊召唤的融合怪兽卡记述的1张陷阱卡从自己的手卡·场上送去墓地（那张卡在场上盖放的场合，翻开确认）。那之后，把那1只融合怪兽从额外卡组特殊召唤。（注：e1仅设置CATEGORY_SPECIAL_SUMMON，漏标了送墓对应的CATEGORY_TOGRAVE，详情见第39行注释）
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,11082056+EFFECT_COUNT_CODE_OATH)
	e1:SetTarget(c11082056.target)
	e1:SetOperation(c11082056.activate)
	c:RegisterEffect(e1)
	-- 这张卡的卡名在规则上也当作「传说之龙 克里底亚」使用。（规则上追加卡名10000060，不能无效也不能复制）
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE)
	e2:SetCode(EFFECT_ADD_CODE)
	e2:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e2:SetValue(10000060)
	c:RegisterEffect(e2)
end
-- 定义可作为融合素材送去墓地的陷阱卡过滤条件
function c11082056.tgfilter(c,e,tp)
	-- 判断该卡是否为陷阱卡，且额外卡组存在以其卡名为素材记述、送墓后有可用格子能特殊召唤的对应融合怪兽
	return c:IsType(TYPE_TRAP) and Duel.IsExistingMatchingCard(c11082056.spfilter,tp,LOCATION_EXTRA,0,1,nil,e,tp,c:GetCode(),c)
end
-- 定义可通过「克里底亚之牙」从额外卡组特殊召唤的融合怪兽过滤条件
function c11082056.spfilter(c,e,tp,code,tc)
	return c:IsType(TYPE_FUSION) and c.material_trap and c:IsCanBeSpecialSummoned(e,0,tp,true,false) and code==c.material_trap
		-- 检查将选中的陷阱卡tc离场后，自己场上是否有足够位置从额外卡组特殊召唤融合怪兽c
		and Duel.GetLocationCountFromEx(tp,tp,tc,c)>0
end
-- 发动时的合法性检测及操作信息声明函数
function c11082056.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动时检查自己的手卡·魔法与陷阱区域是否存在至少1张满足条件的陷阱卡（存在可特召的对应融合怪兽）
	if chk==0 then return Duel.IsExistingMatchingCard(c11082056.tgfilter,tp,LOCATION_HAND+LOCATION_SZONE,0,1,nil,e,tp) end
	-- 设置连锁操作信息：预计从自己额外卡组特殊召唤1只怪兽（未设置CATEGORY_TOGRAVE操作信息，见第39行说明）
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
end
-- 「克里底亚之牙」效果处理函数：选陷阱卡送墓（盖放则确认），成功入墓后再从额外卡组特殊召唤对应融合怪兽
function c11082056.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 向发动玩家提示“请选择要作为融合素材的卡”
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FMATERIAL)  --"请选择要作为融合素材的卡"
	-- 让玩家从自己的手卡·魔法与陷阱区域选择1张满足tgfilter条件的陷阱卡
	local g=Duel.SelectMatchingCard(tp,c11082056.tgfilter,tp,LOCATION_HAND+LOCATION_SZONE,0,1,1,nil,e,tp)
	local tc=g:GetFirst()
	if tc and not tc:IsImmuneToEffect(e) then
		-- 若所选陷阱卡在场上且为里侧表示（盖放），则翻开给对方确认
		if tc:IsOnField() and tc:IsFacedown() then Duel.ConfirmCards(1-tp,tc) end
		local code=tc:GetCode()
		-- 将所选陷阱卡以效果送去墓地（【脚本瑕疵/YGO402】此处以REASON_EFFECT送墓而非cost，但e1:SetCategory仅设CATEGORY_SPECIAL_SUMMON、target也未设CATEGORY_TOGRAVE的SetOperationInfo；常规流程不影响发动与特召，但依赖CATEGORY_TOGRAVE判定的效果或AI会漏识别，建议补充CATEGORY_TOGRAVE）
		Duel.SendtoGrave(tc,REASON_EFFECT)
		if not tc:IsLocation(LOCATION_GRAVE) then return end
		-- 向发动玩家提示“请选择要特殊召唤的卡”
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
		-- 让玩家从自己额外卡组选择1只记述了该陷阱卡卡名的融合怪兽（tc已送墓离场，此处GetLocationCountFromEx传nil重新检查格子）
		local sg=Duel.SelectMatchingCard(tp,c11082056.spfilter,tp,LOCATION_EXTRA,0,1,1,nil,e,tp,code,nil)
		local sc=sg:GetFirst()
		if sc then
			-- 中断当前效果，使“送去墓地”与“特殊召唤”视为不同时处理（对应卡文“那之后”，会造成错时点）
			Duel.BreakEffect()
			-- 无视召唤条件将选出的融合怪兽表侧表示特殊召唤到自己场上（随后调用CompleteProcedure完成正规召唤手续）
			Duel.SpecialSummon(sc,0,tp,tp,true,false,POS_FACEUP)
			sc:CompleteProcedure()
		end
	end
end
