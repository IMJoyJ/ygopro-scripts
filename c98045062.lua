--エネミーコントローラー
-- 效果：
-- ①：可以从以下效果选择1个发动。
-- ●以对方场上1只表侧表示怪兽为对象才能发动。那只对方的表侧表示怪兽的表示形式变更。
-- ●把自己场上1只怪兽解放，以对方场上1只表侧表示怪兽为对象才能发动。那只表侧表示怪兽的控制权直到结束阶段得到。
function c98045062.initial_effect(c)
	-- ①：可以从以下效果选择1个发动。●以对方场上1只表侧表示怪兽为对象才能发动。那只对方的表侧表示怪兽的表示形式变更。●把自己场上1只怪兽解放，以对方场上1只表侧表示怪兽为对象才能发动。那只表侧表示怪兽的控制权直到结束阶段得到。【缺陷提示】e1:SetCategory 仅写了 CATEGORY_POSITION，漏写了 CATEGORY_CONTROL（详见第82行诊断）。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_POSITION)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetHintTiming(TIMING_BATTLE_PHASE+TIMING_STANDBY_PHASE,TIMING_BATTLE_PHASE)
	e1:SetCost(c98045062.cost)
	e1:SetTarget(c98045062.target)
	e1:SetOperation(c98045062.activate)
	c:RegisterEffect(e1)
end
-- 定义 cost 标记函数：在发动检测前将 e:SetLabel(9) 用作是否走正常发动（需支付解放代价）的路径标记，并返回 true
function c98045062.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	e:SetLabel(9)
	return true
end
-- 定义第一个选项的取对象筛选函数 filter1：表侧表示且可以改变表示形式的怪兽
function c98045062.filter1(c)
	return c:IsFaceup() and c:IsCanChangePosition()
end
-- 定义第二个选项的取对象筛选函数 filter2：表侧表示且可以改变控制权的怪兽（传入 ignore_mzone=true，因为先解放再检查空位）
function c98045062.filter2(c)
	return c:IsFaceup() and c:IsControlerCanBeChanged(true)
end
-- 定义第二个选项的解放代价筛选函数 cfilter：检查解放该怪兽 c 后自己是否还有可供控制权转移的可用主要怪兽区空位，且对方场上存在 c 以外可夺取控制权的表侧表示怪兽
function c98045062.cfilter(c,tp)
	-- 检查将怪兽 c 解放离开后，自己主要怪兽区中用于控制权转移（LOCATION_REASON_CONTROL）的可用格子数是否大于0
	return Duel.GetMZoneCount(tp,c,tp,LOCATION_REASON_CONTROL)>0
		-- 且检查对方主要怪兽区中是否存在至少1只除 c 以外满足 filter2（表侧表示、可变更控制权）的怪兽作为对象
		and Duel.IsExistingTarget(c98045062.filter2,tp,0,LOCATION_MZONE,1,c)
end
-- 定义 target 函数：根据 e:GetLabel() 判断是常规发动（b2 检查可解放怪兽）还是被复制效果（直接检查空位和对象），判定两个选项 b1/b2 可用性，让玩家选1项并支付对应解放代价（若有）、取对象、登记操作信息并写入 label
function c98045062.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then
		if e:GetLabel()==0 then
			return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(1-tp) and c98045062.filter1(chkc)
		else
			return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(1-tp) and c98045062.filter2(chkc)
		end
	end
	-- 判定选项1可用性 b1：对方主要怪兽区是否存在至少1只满足 filter1（表侧表示、可变更表示形式）的怪兽可作为对象
	local b1=Duel.IsExistingTarget(c98045062.filter1,tp,0,LOCATION_MZONE,1,nil)
	local b2=nil
	if e:GetLabel()==9 then
		-- 常规发动路径下判定选项2可用性 b2：检查自己场上是否存在至少1只满足 cfilter 的可解放怪兽
		b2=Duel.CheckReleaseGroup(tp,c98045062.cfilter,1,nil,tp)
	else
		-- 非 cost 路径（如复制效果）下判定选项2可用性 b2 的空位部分：检查自己主要怪兽区用于控制权转移的可用格子数是否大于0
		b2=Duel.GetLocationCount(tp,LOCATION_MZONE,tp,LOCATION_REASON_CONTROL)>0
			-- 且检查对方主要怪兽区是否存在至少1只满足 filter2 的表侧表示怪兽可作为对象
			and Duel.IsExistingTarget(c98045062.filter2,tp,0,LOCATION_MZONE,1,nil)
	end
	if chk==0 then
		e:SetLabel(0)
		return b1 or b2
	end
	local sel=0
	-- 向自己发送选择提示：请选择要发动的效果
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EFFECT)  --"请选择要发动的效果"
	if b1 and b2 then
		-- 当两个选项均可用时，让玩家选择选项0（变更表示形式）或选项1（得到控制权）
		sel=Duel.SelectOption(tp,aux.Stringid(98045062,0),aux.Stringid(98045062,1))  --"变更对方场上1只表侧表示怪兽的表示形式/获得对方场上1只表侧表示的怪兽的控制权"
	elseif b1 then
		-- 仅选项1可用时，仅显示选项0（变更表示形式）供玩家确认
		sel=Duel.SelectOption(tp,aux.Stringid(98045062,0))  --"变更对方场上1只表侧表示怪兽的表示形式"
	else
		-- 仅选项2可用时，仅显示选项1（得到控制权）并将结果加1以对齐分支编号
		sel=Duel.SelectOption(tp,aux.Stringid(98045062,1))+1  --"获得对方场上1只表侧表示的怪兽的控制权"
	end
	if sel==0 then
		-- 向自己发送选择提示：请选择要改变表示形式的怪兽
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_POSCHANGE)  --"请选择要改变表示形式的怪兽"
		-- 让玩家从对方主要怪兽区选择1只满足 filter1 的表侧表示怪兽设为当前连锁对象
		local g=Duel.SelectTarget(tp,c98045062.filter1,tp,0,LOCATION_MZONE,1,1,nil)
		-- 登记当前连锁的操作信息：预计变更所选对象怪兽组 g 的表示形式
		Duel.SetOperationInfo(0,CATEGORY_POSITION,g,1,0,0)
	else
		if e:GetLabel()==9 then
			-- 在常规发动路径下，让玩家从自己场上选择1只满足 cfilter 的可解放怪兽
			local rg=Duel.SelectReleaseGroup(tp,c98045062.cfilter,1,1,nil,tp)
			-- 将所选怪兽组 rg 作为发动代价解放（REASON_COST）
			Duel.Release(rg,REASON_COST)
		end
		-- 向自己发送选择提示：请选择要改变控制权的怪兽
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_CONTROL)  --"请选择要改变控制权的怪兽"
		-- 让玩家从对方主要怪兽区选择1只满足 filter2 的表侧表示怪兽设为当前连锁对象
		local g=Duel.SelectTarget(tp,c98045062.filter2,tp,0,LOCATION_MZONE,1,1,nil)
		-- 登记当前连锁的操作信息：预计变更所选对象怪兽组 g 的控制权
		Duel.SetOperationInfo(0,CATEGORY_CONTROL,g,1,0,0)
	end
	e:SetLabel(sel)
end
-- 定义效果处理函数 activate：获取目标怪兽 tc，若仍与效果关联且处于表侧表示，则按 label 执行变更表示形式（0）或得到控制权直到结束阶段（1）
function c98045062.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁的第一个（也是唯一一个）对象怪兽 tc
	local tc=Duel.GetFirstTarget()
	if tc and tc:IsRelateToEffect(e) and tc:IsFaceup() then
		if e:GetLabel()==0 then
			-- 将目标表侧表示怪兽 tc 的表示形式变更（表侧攻击→表侧守备，表侧守备→表侧攻击）
			Duel.ChangePosition(tc,POS_FACEUP_DEFENSE,0,POS_FACEUP_ATTACK,0)
		else
			-- 【真实缺陷 / YGO402】此处执行获得控制权操作（直到结束阶段），但第8行发动型效果 e1 的 SetCategory 仅声明了 CATEGORY_POSITION，未包含 CATEGORY_CONTROL。影响：依赖 e:IsHasCategory(CATEGORY_CONTROL) 的效果判定或检测逻辑无法识别此卡具有改变控制权效果。正确思路：将第8行改为 e1:SetCategory(CATEGORY_POSITION+CATEGORY_CONTROL)。
			Duel.GetControl(tc,tp,PHASE_END,1)
		end
	end
end
