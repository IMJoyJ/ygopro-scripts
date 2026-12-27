--剣闘調教
-- 效果：
-- 场上有名字带有「剑斗兽」的怪兽存在的场合，可以从以下效果选择1个发动。
-- ●选择对方场上表侧表示存在的1只怪兽，把表示形式变更。
-- ●选择对方场上1只名字带有「剑斗兽」的怪兽直到结束阶段时得到控制权。
function c9780364.initial_effect(c)
	-- 场上有名字带有「剑斗兽」的怪兽存在的场合，可以从以下效果选择1个发动。●选择对方场上表侧表示存在的1只怪兽，把表示形式变更。●选择对方场上1只名字带有「剑斗兽」的怪兽直到结束阶段时得到控制权。【缺陷提示】e1:SetCategory 仅写了 CATEGORY_POSITION，漏写了 CATEGORY_CONTROL（详见第58行诊断）。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_POSITION)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCondition(c9780364.condition)
	e1:SetTarget(c9780364.target)
	e1:SetOperation(c9780364.activate)
	c:RegisterEffect(e1)
end
-- 定义发动条件筛选函数 cfilter：表侧表示且字段属于「剑斗兽」（0x1019）的怪兽
function c9780364.cfilter(c)
	return c:IsFaceup() and c:IsSetCard(0x1019)
end
-- 定义发动条件 condition：检查双方主要怪兽区（LOCATION_MZONE）中是否存在至少1只满足 cfilter 的表侧表示「剑斗兽」怪兽
function c9780364.condition(e,tp,eg,ep,ev,re,r,rp)
	-- 判断自己或对方场上是否存在至少1只表侧表示的「剑斗兽」怪兽
	return Duel.IsExistingMatchingCard(c9780364.cfilter,tp,LOCATION_MZONE,LOCATION_MZONE,1,nil)
end
-- 定义第一个选项的取对象筛选函数 filter：表侧表示、可成为效果对象、且可以改变表示形式的怪兽
function c9780364.filter(c,e)
	return c:IsFaceup() and c:IsCanBeEffectTarget(e) and c:IsCanChangePosition()
end
-- 定义第二个选项的取对象筛选函数 filter2：表侧表示、「剑斗兽」字段、且可以改变控制权的怪兽
function c9780364.filter2(c)
	return c:IsFaceup() and c:IsSetCard(0x1019) and c:IsAbleToChangeControler()
end
-- 定义发动与取对象函数 target：根据对方场上是否存在可夺取控制权的「剑斗兽」怪兽决定可选选项（1项或2项），按玩家选择（sel）选取目标怪兽设为对象并登记操作信息，将所选选项存入 e:SetLabel(sel)
function c9780364.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(1-tp) and chkc:IsFaceup() end
	-- 发动条件检测：检查对方场上是否存在至少1只表侧表示怪兽（可作为发动前提对象）
	if chk==0 then return Duel.IsExistingTarget(Card.IsFaceup,tp,0,LOCATION_MZONE,1,nil) end
	-- 获取对方场上所有满足 filter（表侧表示、可取对象、可变更表示形式）的怪兽组 g
	local g=Duel.GetMatchingGroup(c9780364.filter,tp,0,LOCATION_MZONE,nil,e)
	-- 获取对方场上所有满足 filter2（表侧表示、剑斗兽、可变更控制权）的怪兽组 cg
	local cg=Duel.GetMatchingGroup(c9780364.filter2,tp,0,LOCATION_MZONE,nil)
	local sel=0
	-- 向自己发送选择提示：请选择要发动的效果
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EFFECT)  --"请选择要发动的效果"
	if cg:GetCount()==0 then
		-- 若对方场上没有可夺取控制权的「剑斗兽」怪兽（cg 为空），则仅提供选项0（表示形式变更）
		sel=Duel.SelectOption(tp,aux.Stringid(9780364,0))  --"表示形式变更"
	-- 否则提供选项0（表示形式变更）与选项1（得到控制权）供自己选择
	else sel=Duel.SelectOption(tp,aux.Stringid(9780364,0),aux.Stringid(9780364,1)) end  --"表示形式变更/得到控制权"
	if sel==0 then
		-- 向自己发送选择提示：请选择要改变表示形式的怪兽
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_POSCHANGE)  --"请选择要改变表示形式的怪兽"
		local sg=g:Select(tp,1,1,nil)
		-- 将选择的怪兽组 sg 设为当前连锁的效果对象
		Duel.SetTargetCard(sg)
		-- 登记表示形式变更的操作信息。【顺带问题】此处第3个参数误传了候选全集 g 而非实际选中的目标 sg
		Duel.SetOperationInfo(0,CATEGORY_POSITION,g,1,0,0)
	else
		-- 向自己发送选择提示：请选择要改变控制权的怪兽
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_CONTROL)  --"请选择要改变控制权的怪兽"
		local sg=cg:Select(tp,1,1,nil)
		-- 将选择的怪兽组 sg 设为当前连锁的效果对象
		Duel.SetTargetCard(sg)
		-- 登记改变控制权的操作信息。【顺带问题】此处第3个参数误传了第一个选项的候选全集 g 而非实际选中的目标 sg
		Duel.SetOperationInfo(0,CATEGORY_CONTROL,g,1,0,0)
	end
	e:SetLabel(sel)
end
-- 定义效果处理函数 activate：获取目标怪兽 tc，若仍与效果关联且表侧表示，则按 label 执行变更表示形式（0）或得到控制权直到结束阶段（1）
function c9780364.activate(e,tp,eg,ep,ev,re,r,rp)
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
