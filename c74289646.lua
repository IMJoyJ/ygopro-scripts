--犀子の王様
-- 效果：
-- ①：1回合1次，卡的效果发动时才能发动（伤害步骤也能发动）。掷1次骰子。这个效果的发动时积累的连锁数量的以下效果适用。
-- ●2个：这张卡的攻击力直到回合结束时上升出现的数目×500。
-- ●3个：给与对方为出现的数目×500伤害。
-- ●4个以上：把最多有出现的数目数量的场上的卡破坏。
function c74289646.initial_effect(c)
	-- ①：1回合1次，卡的效果发动时才能发动（伤害步骤也能发动）。掷1次骰子。这个效果的发动时积累的连锁数量的以下效果适用。●2个：这张卡的攻击力直到回合结束时上升出现的数目×500。●3个：给与对方为出现的数目×500伤害。●4个以上：把最多有出现的数目数量的场上的卡破坏。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_QUICK_O)
	e1:SetCategory(CATEGORY_DICE+CATEGORY_ATKCHANGE+CATEGORY_DAMAGE+CATEGORY_DESTROY)
	e1:SetCode(EVENT_CHAINING)
	e1:SetProperty(EFFECT_FLAG_DAMAGE_STEP)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(1)
	e1:SetTarget(c74289646.target)
	e1:SetOperation(c74289646.operation)
	c:RegisterEffect(e1)
end
-- 定义发动校验与动态操作信息函数：始终允许发动（在满足EVENT_CHAINING等框架条件下），并依据发动时的连锁序号cl（2、3、≥4）动态更新本效果的分类、属性（如cl==3时设置目标玩家为对方）与操作信息。
function c74289646.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 获取当前发动时积累的连锁序号cl（注意：在target阶段即本效果自身对应的连锁编号）。
	local cl=Duel.GetCurrentChain()
	if chk==0 then return true end
	if cl==2 then
		e:SetCategory(CATEGORY_DICE+CATEGORY_ATKCHANGE)
	end
	if cl==3 then
		e:SetCategory(CATEGORY_DICE+CATEGORY_DAMAGE)
		e:SetProperty(EFFECT_FLAG_DAMAGE_STEP+EFFECT_FLAG_PLAYER_TARGET)
		-- 当连锁数为3时，将本效果的对象玩家设为对方（1-tp）。
		Duel.SetTargetPlayer(1-tp)
		-- 当连锁数为3时，登记当前连锁的掷骰子操作信息（我方掷1次）。
		Duel.SetOperationInfo(0,CATEGORY_DICE,nil,0,tp,1)
		-- 当连锁数为3时，登记当前连锁的对对方造成效果伤害的操作信息（数值不确定故设为0）。
		Duel.SetOperationInfo(0,CATEGORY_DAMAGE,nil,0,1-tp,0)
	end
	if cl>=4 then
		e:SetCategory(CATEGORY_DICE+CATEGORY_DESTROY)
		-- 当连锁数为4及以上时，获取双方场上全部卡片组成的卡片组g。
		local g=Duel.GetMatchingGroup(aux.TRUE,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,nil)
		-- 当连锁数为4及以上时，登记当前连锁的破坏操作信息（至少破坏1张场上卡片）。
		Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,1,0,0)
	end
end
-- 定义效果处理函数：获取当前连锁序号cl，掷1次骰子得到点数d，并按cl分别执行攻击力上升d×500（cl==2且自身仍与效果有联系）、给对方d×500效果伤害（cl==3）或选最多d张场上卡破坏（cl>=4且场上有卡）。
function c74289646.operation(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 在效果处理时再次读取当前连锁序号cl。
	local cl=Duel.GetCurrentChain()
	-- 由发动方（tp）掷1次骰子，结果点数存入d（1～6）。
	local d=Duel.TossDice(tp,1)
	-- 获取在target阶段设定的对象玩家p（仅当cl==3时设为对方）。
	local p=Duel.GetChainInfo(0,CHAININFO_TARGET_PLAYER)
	-- 获取处理时双方场上全部卡片组成的卡片组g（仅当cl>=4分支使用）。
	local g=Duel.GetMatchingGroup(aux.TRUE,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,nil)
	if cl==2 and c:IsRelateToEffect(e) then
		-- ●2个：这张卡的攻击力直到回合结束时上升出现的数目×500。（注：第48行缺少RESET_DISABLE，见id 15）
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_UPDATE_ATTACK)
		-- 【真实缺陷 / YGO401】缺少 RESET_DISABLE：官方补充说明（cid=19491）已明确写明“当这张怪兽效果被无效化时，上升出现数目×500的效果不再适用”，亦符合 FAQ 18191 规则。虽然本效果未设置 EFFECT_FLAG_CANNOT_DISABLE，但在缺少 RESET_DISABLE 的情况下，当《犀子国王》被《无限泡影》《效果遮蒙者》等临时无效或《技能抽取》无效后，攻击力增益只是在无效期间被压制而未被重置——一旦《技能抽取》离场或临时无效解除，增益会错误恢复/回弹。正确做法：改为 e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_DISABLE+RESET_PHASE+PHASE_END)。
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		e1:SetValue(d*500)
		c:RegisterEffect(e1)
	end
	if cl==3 then
		-- ●3个：给与对方（对象玩家p）出现数目×500点的效果伤害（REASON_EFFECT）。
		Duel.Damage(p,d*500,REASON_EFFECT)
	end
	if cl>=4 and g:GetCount()>0 then
		local ct=math.min(g:GetCount(),d)
		-- ●4个以上：向发动方提示“请选择要破坏的卡”的选择消息。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)  --"请选择要破坏的卡"
		local sg=g:Select(tp,1,ct,nil)
		-- 手动为已选择的卡片组sg播放被选中的提示动画效果（不取对象选择）。
		Duel.HintSelection(sg)
		-- ●4个以上：以效果破坏（REASON_EFFECT）方式破坏选定的卡片组sg（1至场上卡数与骰子点数的较小值）。
		Duel.Destroy(sg,REASON_EFFECT)
	end
end
