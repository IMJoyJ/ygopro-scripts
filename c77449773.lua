--サイバネット・クロスワイプ
-- 效果：
-- ①：把自己场上1只电子界族怪兽解放，以场上1张卡为对象才能发动。那张卡破坏。
function c77449773.initial_effect(c)
	-- ①：把自己场上1只电子界族怪兽解放，以场上1张卡为对象才能发动。那张卡破坏。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_DESTROY)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_END_PHASE)
	e1:SetCost(c77449773.cost)
	e1:SetTarget(c77449773.target)
	e1:SetOperation(c77449773.activate)
	c:RegisterEffect(e1)
end
-- 发动代价辅助函数：将Label置为1，用于在target中区分是否刚通过cost检查并执行解放
function c77449773.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	e:SetLabel(1)
	return true
end
-- 破坏对象候选过滤函数：排除被解放怪兽（tc）的装备卡以及本卡自身（ec）
function c77449773.desfilter(c,tc,ec)
	return c:GetEquipTarget()~=tc and c~=ec
end
-- 解放代价怪兽筛选函数：筛选电子界族怪兽，并确认在将其解放后场上仍至少存在1张可成为对象的其他卡
function c77449773.costfilter(c,ec,tp)
	-- 要求怪兽为电子界族，且排除自身后场上仍有符合c77449773.desfilter的可取对象卡
	return c:IsRace(RACE_CYBERSE) and Duel.IsExistingTarget(c77449773.desfilter,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,c,c,ec)
end
-- 发动目标与代价处理函数：根据Label在发动检测时联动校验解放cost与取对象，发动时实际解放1只电子界族怪兽并选择场上1张卡作为破坏对象
function c77449773.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	local c=e:GetHandler()
	-- [真实脚本缺陷/YGO304] chkc分支漏掉了排除本卡自身（and chkc~=c），与同函数Duel.IsExistingTarget和Duel.SelectTarget均排除c不一致；当暗迁士等转移对象的效果触发校验时，可能误将正在发动的本卡自身设为破坏对象，应修正为if chkc then return chkc:IsOnField() and chkc~=c end
	if chkc then return chkc:IsOnField() end
	if chk==0 then
		if e:GetLabel()==1 then
			e:SetLabel(0)
			-- 发动检测（带cost）分支：检查自己场上是否存在至少1只满足c77449773.costfilter的可解放电子界族怪兽（排除自身c）
			return Duel.CheckReleaseGroup(tp,c77449773.costfilter,1,c,c,tp)
		else
			-- 发动检测（无cost）分支：检查场上除本卡自身外是否存在至少1张可成为对象的卡
			return Duel.IsExistingTarget(nil,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,c)
		end
	end
	if e:GetLabel()==1 then
		e:SetLabel(0)
		-- 让玩家从自己场上选择1只满足c77449773.costfilter的电子界族怪兽作为解放代价（排除自身c）
		local sg=Duel.SelectReleaseGroup(tp,c77449773.costfilter,1,1,c,c,tp)
		-- 将选中的电子界族怪兽以REASON_COST原因解放
		Duel.Release(sg,REASON_COST)
	end
	-- 向玩家发送提示消息：请选择要破坏的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)  --"请选择要破坏的卡"
	-- 让玩家从双方场上选择1张除本卡自身外的卡设为破坏对象
	local g=Duel.SelectTarget(tp,nil,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,1,c)
	-- 登记效果信息：将目标卡g作为破坏对象（数量1）
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,1,0,0)
end
-- 效果处理函数：获取目标卡，若仍与本效果保持关联则将其破坏
function c77449773.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 获取发动时指定的第1个效果对象卡
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) then
		-- 以REASON_EFFECT原因破坏目标卡
		Duel.Destroy(tc,REASON_EFFECT)
	end
end
