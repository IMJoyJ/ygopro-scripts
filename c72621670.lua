--ダブルマジックアームバインド
-- 效果：
-- ①：把自己场上2只怪兽解放，以对方场上2只表侧表示怪兽为对象才能发动。那2只表侧表示怪兽的控制权直到自己结束阶段得到。
function c72621670.initial_effect(c)
	-- ①：把自己场上2只怪兽解放，以对方场上2只表侧表示怪兽为对象才能发动。那2只表侧表示怪兽的控制权直到自己结束阶段得到。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_CONTROL)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_END_PHASE)
	e1:SetCost(c72621670.cost)
	e1:SetTarget(c72621670.target)
	e1:SetOperation(c72621670.activate)
	c:RegisterEffect(e1)
end
-- 定义发动代价函数：仅将效果的标签设为1（用于告知target函数进入需支付解放代价的流程）并始终返回true，实际的解放合法性检查与解放操作延后到target函数中结合取对象条件一起完成。
function c72621670.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	e:SetLabel(1)
	return true
end
-- 定义可夺取控制权的目标怪兽过滤函数：要求对方怪兽为表侧表示，并试图传入check参数检测是否能够改变控制权（注：第21行误用了不接收参数的IsAbleToChangeControler，导致check被忽略）。
function c72621670.filter(c,check)
	-- 【真实缺陷 / LUA105】API误用导致参数被静默忽略：ocgcore/libcard.cpp 中 Card.IsAbleToChangeControler 仅接受0个额外参数（只检查 EFFECT_CANNOT_CHANGE_CONTROL），传入的 check 参数完全不会生效；此处本意应调用 Card.IsControlerCanBeChanged(check) 以在 check=false 时一并校验我方可用怪兽区空位（以及 MR<=4 规则下陷阱怪兽的魔陷区空位）。影响：chkc 合法性校验及非 cost 路径（e:GetLabel()==0 的 chk==0 分支）缺少空位检测；MR<=4 下陷阱怪兽控制权转移亦缺魔陷区校验。正确做法：改为 c:IsControlerCanBeChanged(check)。
	return c:IsFaceup() and c:IsAbleToChangeControler(check)
end
-- 定义2只解放卡组合的合法性校验函数：确保解放这组卡后我方仍有超过1个可用于控制权转移的怪兽区空位、所选卡均为合法可解放对象，且除去被解放的卡外对方场上仍存在至少2只可作为对象的表侧表示怪兽。
function c72621670.fselect(g,tp)
	-- 检查将卡片组g解放离场后，我方怪兽区域用于控制权转移（LOCATION_REASON_CONTROL）的可用空位数量是否大于1（即至少2格）。
	return Duel.GetMZoneCount(tp,g,tp,LOCATION_REASON_CONTROL)>1
		-- 校验候选卡片组g中的全部卡片是否都是我方当前可合法解放的卡（含代替解放效果支持的卡片）。
		and Duel.CheckReleaseGroup(tp,aux.IsInGroup,g:GetCount(),nil,g)
		-- 检查排除卡片组g后，对方怪兽区是否仍存在至少2只满足filter条件且可被选为效果对象的怪兽（传入true意图跳过空位检查，但因filter误调IsAbleToChangeControler而无效）。
		and Duel.IsExistingTarget(c72621670.filter,tp,0,LOCATION_MZONE,2,g,true)
end
-- 定义发动校验与取对象函数：兼顾校验回放（chkc）、支付2只解放代价及选取对方2只表侧表示怪兽作为控制权转移对象。
function c72621670.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(1-tp) and c72621670.filter(chkc,false) end
	if chk==0 then
		if e:GetLabel()==1 then
			e:SetLabel(0)
			-- 获取我方当前可用于非上级召唤解放的怪兽卡片组（含类似暗影敌托邦等额外可解放卡）。
			local rg=Duel.GetReleaseGroup(tp)
			return rg:CheckSubGroup(c72621670.fselect,2,2,tp)
		else
			-- 在非代价标记路径的发动校验中，检查对方怪兽区是否存在至少2只满足filter条件且可被选为对象的怪兽（传入false意图检查空位，但因filter误用IsAbleToChangeControler而被忽略）。
			return Duel.IsExistingTarget(c72621670.filter,tp,0,LOCATION_MZONE,2,nil,false)
		end
	end
	if e:GetLabel()==1 then
		e:SetLabel(0)
		-- 重新获取我方当前可用于解放的怪兽卡片组，供实际选择解放代价使用。
		local rg=Duel.GetReleaseGroup(tp)
		-- 向发动方提示“请选择要解放的卡”的选择消息。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RELEASE)  --"请选择要解放的卡"
		local sg=rg:SelectSubGroup(tp,c72621670.fselect,false,2,2,tp)
		-- 处理卡片组sg中涉及的代替解放效果（如暗影敌托邦），强制消耗其使用次数。
		aux.UseExtraReleaseCount(sg,tp)
		-- 以代价原因（REASON_COST）将选定的2只怪兽解放。
		Duel.Release(sg,REASON_COST)
	end
	-- 向发动方提示“请选择要改变控制权的怪兽”的选择消息。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_CONTROL)  --"请选择要改变控制权的怪兽"
	-- 让发动方从对方怪兽区选择2只满足filter条件的怪兽并设为当前连锁的对象（同时传入false，但因filter误用IsAbleToChangeControler导致空位校验未生效）。
	local g=Duel.SelectTarget(tp,c72621670.filter,tp,0,LOCATION_MZONE,2,2,nil,false)
	-- 登记当前连锁的预期操作信息为改变控制权，对象为g、数量为2。
	Duel.SetOperationInfo(0,CATEGORY_CONTROL,g,2,0,0)
end
-- 定义效果处理时的对象复核过滤函数：要求目标怪兽仍与本效果保持联系且处于表侧表示。
function c72621670.tfilter(c,e)
	return c:IsRelateToEffect(e) and c:IsFaceup()
end
-- 定义效果处理函数：筛选仍与本效果有联系且为表侧表示的对象怪兽，若不足2只则不处理；否则将这2只怪兽的控制权转移给我方直到自己下一个结束阶段。
function c72621670.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁的全部对象卡，并过滤出仍与本效果保持联系且表侧表示的怪兽组g。
	local g=Duel.GetChainInfo(0,CHAININFO_TARGET_CARDS):Filter(c72621670.tfilter,nil,e)
	if g:GetCount()<2 then return end
	local rct=1
	-- 计算控制权返还计数：若当前不是我方回合，则将结束阶段计数rct设为2（历经对方当前结束阶段与我方下一结束阶段），否则为1（本回合自己结束阶段返还）。
	if Duel.GetTurnPlayer()~=tp then rct=2 end
	-- 将过滤后的2只怪兽的控制权转移给我方，持续到第rct个结束阶段为止。
	Duel.GetControl(g,tp,PHASE_END,rct)
end
