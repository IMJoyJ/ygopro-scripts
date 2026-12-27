--フューチャー・ヴィジョン
-- 效果：
-- 只要这张卡在场上存在，自己或者对方对怪兽的召唤成功时，选择那1只怪兽从游戏中除外。从召唤的怪兽的控制者来看的下次的自己的准备阶段时，这个效果除外的怪兽表侧攻击表示回到场上。
function c87902575.initial_effect(c)
	-- 场地魔法卡发动（作为效果处理入口，发动时清空记录被自身除外怪兽的卡片组，无直接对应卡文句子，属于脚本初始化辅助）。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetTarget(c87902575.clear)
	c:RegisterEffect(e1)
	local ng=Group.CreateGroup()
	ng:KeepAlive()
	e1:SetLabelObject(ng)
	-- 只要这张卡在场上存在，自己或者对方对怪兽的召唤成功时，选择那1只怪兽从游戏中除外。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(87902575,0))  --"除外"
	e2:SetCategory(CATEGORY_REMOVE)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_F)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetRange(LOCATION_FZONE)
	e2:SetCode(EVENT_SUMMON_SUCCESS)
	e2:SetTarget(c87902575.rmtg)
	e2:SetOperation(c87902575.rmop)
	e2:SetLabelObject(e1)
	c:RegisterEffect(e2)
	-- 从召唤的怪兽的控制者来看的下次的自己的准备阶段时，这个效果除外的怪兽表侧攻击表示回到场上。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(87902575,1))  --"返回场上"
	e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_F)
	e3:SetRange(LOCATION_FZONE)
	e3:SetCode(EVENT_PHASE+PHASE_STANDBY)
	e3:SetCountLimit(1)
	e3:SetCondition(c87902575.retcon)
	e3:SetOperation(c87902575.retop)
	e3:SetLabelObject(e1)
	c:RegisterEffect(e3)
	-- 脚本维护用不入连锁效果：在主要阶段1开始时清理已失去关联或属于当前回合玩家的除外怪兽记录（确保下次自己的准备阶段回归逻辑不残留旧数据）。
	local e4=Effect.CreateEffect(c)
	e4:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e4:SetCode(EVENT_PHASE_START+PHASE_MAIN1)
	e4:SetRange(LOCATION_FZONE)
	e4:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e4:SetCountLimit(1)
	e4:SetOperation(c87902575.clearop)
	e4:SetLabelObject(e1)
	c:RegisterEffect(e4)
end
-- 发动时执行的Target回调：恒返回true允许发动，并在发动时清空e1的LabelObject所保存的暂时除外怪兽组。
function c87902575.clear(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	e:GetLabelObject():Clear()
end
-- 除外效果e2的Target回调：检测通常召唤成功的那1只怪兽是否在场上且能否成为本效果的对象。
function c87902575.rmtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return false end
	if chk==0 then return eg:GetFirst():IsOnField()
		and eg:GetFirst():IsCanBeEffectTarget(e) end
	-- 将通常召唤成功的那1只怪兽设为本连锁的对象卡。
	Duel.SetTargetCard(eg:GetFirst())
	-- 登记操作信息：本连锁预计除外1只对象怪兽。
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,eg,1,0,0)
end
-- 除外效果e2的Operation回调：将对象怪兽以表侧暂时除外，并与这张场地魔法卡建立关联后加入记录组。
function c87902575.rmop(e,tp,eg,ep,ev,re,r,rp)
	local tc=eg:GetFirst()
	-- 确认对象怪兽仍与本效果相关联且位于怪兽区域，将其表侧暂时除外（REASON_TEMPORARY）并判定除外成功。
	if tc:IsRelateToEffect(e) and tc:IsLocation(LOCATION_MZONE) and Duel.Remove(tc,POS_FACEUP,REASON_EFFECT+REASON_TEMPORARY)~=0 then
		tc:CreateRelation(e:GetHandler(),RESET_EVENT+RESETS_STANDARD)
		e:GetLabelObject():GetLabelObject():AddCard(tc)
	end
end
-- 过滤辅助函数：筛选仍与场地魔法卡ec有关联且此前控制者为tp的怪兽。
function c87902575.retfilter(c,ec,tp)
	return c:IsRelateToCard(ec) and c:IsPreviousControler(tp)
end
-- 回归效果e3的Condition回调：检查记录组中是否存在属于当前回合玩家且仍与本卡关联的被除外怪兽。
function c87902575.retcon(e,tp,eg,ep,ev,re,r,rp)
	local g=e:GetLabelObject():GetLabelObject()
	-- 判断记录组中满足当前回合玩家回归条件的怪兽数量是否大于0。
	return g:FilterCount(c87902575.retfilter,nil,e:GetHandler(),Duel.GetTurnPlayer())>0
end
-- 回归效果e3的Operation回调：取出当前回合玩家需要回归的怪兽组，若空余怪兽区不足则由其选择能回归的怪兽并把其余送去墓地，最后将选中怪兽表侧攻击表示返回场上。
function c87902575.retop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前回合玩家p（即怪兽的原控制者）。
	local p=Duel.GetTurnPlayer()
	local lg=e:GetLabelObject():GetLabelObject()
	local g=lg:Filter(c87902575.retfilter,nil,e:GetHandler(),p)
	lg:Sub(g)
	-- 获取当前回合玩家p的怪兽区域可用空格数ft。
	local ft=Duel.GetLocationCount(p,LOCATION_MZONE)
	if g:GetCount()>ft then
		local sg=g
		-- 当回归怪兽数大于怪兽区空位时，提示玩家p选择要回到场上的怪兽。
		Duel.Hint(HINT_SELECTMSG,p,aux.Stringid(87902575,2))  --"请选择要回到场上的卡"
		g=g:Select(p,ft,ft,nil)
		sg:Sub(g)
		-- 因怪兽区空位不足，将无法回到场上的剩余除外怪兽sg以效果原因送去墓地。注：静态分析YGO402提示e3缺少CATEGORY_TOGRAVE，但此处送墓属于返回场上时格子不足的规则兜底条件分支而非卡文主效果（e3主操作Duel.ReturnToField无对应CATEGORY常量），一般属误报/合法兜底分支。
		Duel.SendtoGrave(sg,REASON_EFFECT)
	end
	local tc=g:GetFirst()
	while tc do
		-- 将被选中的暂时除外怪兽tc以表侧攻击表示返回场上。
		Duel.ReturnToField(tc,POS_FACEUP_ATTACK)
		tc=g:GetNext()
	end
end
-- 清理过滤函数：选出已不再与场地魔法卡ec关联，或原控制者为当前回合玩家tp的怪兽。
function c87902575.clfilter(c,ec,tp)
	return (not c:IsRelateToCard(ec)) or c:IsPreviousControler(tp)
end
-- 清理效果e4的Operation回调：在主要阶段1开始时从记录组中移除失效关联或当前回合玩家的怪兽。
function c87902575.clearop(e,tp,eg,ep,ev,re,r,rp)
	-- 执行记录组清理，移除符合clfilter条件的卡片以免后续准备阶段重复触发或残留旧数据。
	e:GetLabelObject():GetLabelObject():Remove(c87902575.clfilter,nil,e:GetHandler(),Duel.GetTurnPlayer())
end
