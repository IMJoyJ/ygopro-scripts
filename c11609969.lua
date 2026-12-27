--DD魔導賢者ケプラー
-- 效果：
-- ←10 【灵摆】 10→
-- ①：自己不是「DD」怪兽不能灵摆召唤。这个效果不会被无效化。
-- ②：自己准备阶段发动。这张卡的灵摆刻度下降2（最少到1）。那之后，持有这张卡的灵摆刻度数值以上的等级的除「DD」怪兽以外的自己场上的怪兽全部破坏。
-- 【怪兽效果】
-- 这个卡名的怪兽效果1回合只能使用1次。
-- ①：这张卡召唤·特殊召唤的场合，可以从以下效果选择1个发动。
-- ●以自己场上1张其他的「DD」卡为对象才能发动。那张卡回到手卡。
-- ●从卡组把1张「契约书」卡加入手卡。
function c11609969.initial_effect(c)
	-- 注册灵摆怪兽的通用属性（灵摆区域的发动及灵摆召唤能力）。
	aux.EnablePendulumAttribute(c)
	-- 【灵摆效果】①：自己不是「DD」怪兽不能灵摆召唤。这个效果不会被无效化。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD)
	e2:SetRange(LOCATION_PZONE)
	e2:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
	e2:SetProperty(EFFECT_FLAG_PLAYER_TARGET+EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_CAN_FORBIDDEN)
	e2:SetTargetRange(1,0)
	e2:SetTarget(c11609969.splimit)
	c:RegisterEffect(e2)
	-- 【灵摆效果】②：自己准备阶段发动。这张卡的灵摆刻度下降2（最少到1）。那之后，持有这张卡的灵摆刻度数值以上的等级的除「DD」怪兽以外的自己场上的怪兽全部破坏。
	local e3=Effect.CreateEffect(c)
	e3:SetCategory(CATEGORY_DESTROY)
	e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_F)
	e3:SetRange(LOCATION_PZONE)
	e3:SetCode(EVENT_PHASE+PHASE_STANDBY)
	e3:SetCountLimit(1)
	e3:SetCondition(c11609969.sccon)
	e3:SetTarget(c11609969.sctg)
	e3:SetOperation(c11609969.scop)
	c:RegisterEffect(e3)
	-- 【怪兽效果】①：这张卡召唤·特殊召唤的场合，可以从以下效果选择1个发动。●以自己场上1张其他的「DD」卡为对象才能发动。那张卡回到手卡。●从卡组把1张「契约书」卡加入手卡。（这个卡名的怪兽效果1回合只能使用1次）
	local e4=Effect.CreateEffect(c)
	e4:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e4:SetCode(EVENT_SUMMON_SUCCESS)
	e4:SetProperty(EFFECT_FLAG_CARD_TARGET+EFFECT_FLAG_DAMAGE_STEP+EFFECT_FLAG_DELAY)
	e4:SetCountLimit(1,11609969)
	e4:SetTarget(c11609969.thtg)
	e4:SetOperation(c11609969.thop)
	c:RegisterEffect(e4)
	local e5=e4:Clone()
	e5:SetCode(EVENT_SPSUMMON_SUCCESS)
	c:RegisterEffect(e5)
end
-- 灵摆召唤限制过滤：禁止灵摆召唤非「DD」（0xaf）字段的怪兽。
function c11609969.splimit(e,c,tp,sumtp,sumpos)
	return not c:IsSetCard(0xaf) and bit.band(sumtp,SUMMON_TYPE_PENDULUM)==SUMMON_TYPE_PENDULUM
end
-- 灵摆②效果的发动条件：仅在自己的准备阶段触发。
function c11609969.sccon(e,tp,eg,ep,ev,re,r,rp)
	-- 检查当前回合玩家是否为控制者 tp。
	return Duel.GetTurnPlayer()==tp
end
-- 破坏怪兽的过滤条件：表侧表示、非「DD」（0xaf）字段且等级在指定刻度 lv 以上的怪兽。
function c11609969.filter(c,lv)
	return c:IsFaceup() and not c:IsSetCard(0xaf) and c:IsLevelAbove(lv)
end
-- 灵摆②效果的发动检查与信息设置：计算刻度下降2后的预计刻度（最低为1），若当前刻度大于1则登记破坏操作信息。
function c11609969.sctg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	local scl=math.max(1,e:GetHandler():GetLeftScale()-2)
	-- 获取自己怪兽区中等级在预计新刻度 scl 以上的非「DD」表侧怪兽组 g。
	local g=Duel.GetMatchingGroup(c11609969.filter,tp,LOCATION_MZONE,0,nil,scl)
	if e:GetHandler():GetLeftScale()>1 then
		-- 设置当前连锁的破坏操作信息，对象为预计要破坏的怪兽组 g。
		Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,g:GetCount(),0,0)
	end
end
-- 灵摆②效果的处理：若自身仍在场且左刻度大于1，则将左右刻度同时下降2（最低降至1），再破坏符合新刻度条件的非「DD」怪兽。
function c11609969.scop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) or c:GetLeftScale()==1 then return end
	local scl=2
	if c:GetLeftScale()==2 then scl=1 end
	-- 为这张卡注册降低左刻度的单卡效果（最少降至1，若原刻度为2则只降1）。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_UPDATE_LSCALE)
	e1:SetValue(-scl)
	e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_DISABLE)
	c:RegisterEffect(e1)
	local e2=e1:Clone()
	e2:SetCode(EFFECT_UPDATE_RSCALE)
	c:RegisterEffect(e2)
	-- 重新获取自己怪兽区中等级在降低后新左刻度以上的非「DD」表侧怪兽组 g。
	local g=Duel.GetMatchingGroup(c11609969.filter,tp,LOCATION_MZONE,0,nil,c:GetLeftScale())
	if g:GetCount()>0 then
		-- 中断处理（BreakEffect），使刻度下降与后续破坏怪兽视为不同时处理。
		Duel.BreakEffect()
		-- 以效果原因破坏满足条件的非「DD」怪兽组 g。
		Duel.Destroy(g,REASON_EFFECT)
	end
end
-- 怪兽效果选项1的过滤条件：表侧表示、属于「DD」（0xaf）字段且能返回手卡的卡。
function c11609969.filter1(c)
	return c:IsFaceup() and c:IsSetCard(0xaf) and c:IsAbleToHand()
end
-- 怪兽效果选项2的过滤条件：属于「契约书」（0xae）字段且能加入手卡的卡。
function c11609969.filter2(c)
	return c:IsSetCard(0xae) and c:IsAbleToHand()
end
-- 怪兽效果的发动检查与选项决定：判定两个选项的可用性并让玩家择一发动（注意第87行 if chkc 缺少控制者限定）。
function c11609969.thtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 【脚本缺陷/YGO304】对象转移校验 if chkc 仅检查了 chkc:IsOnField()、filter1 与不等于自身，漏写了 chkc:IsControler(tp)。卡文明确限定为“自己场上”1张其他的「DD」卡，且同函数第88、100行均为单侧 (tp,LOCATION_ONFIELD,0)；在发生对象转移时，对方场上的表侧「DD」卡会被误判为合法对象。应补上 chkc:IsControler(tp)。
	if chkc then return chkc:IsOnField() and c11609969.filter1(chkc) and chkc~=e:GetHandler() end
	-- 检查选项1是否可发动：自己场上除这张卡自身以外存在可作为对象的表侧「DD」卡。
	local b1=Duel.IsExistingTarget(c11609969.filter1,tp,LOCATION_ONFIELD,0,1,e:GetHandler())
	-- 检查选项2是否可发动：自己卡组存在可加入手卡的「契约书」卡。
	local b2=Duel.IsExistingMatchingCard(c11609969.filter2,tp,LOCATION_DECK,0,1,nil)
	if chk==0 then return b1 or b2 end
	local op=0
	-- 若两个选项都可用，则弹窗让玩家 tp 在“弹回自己场上DD卡”和“检索契约书卡”之间选择。
	if b1 and b2 then op=Duel.SelectOption(tp,aux.Stringid(11609969,0),aux.Stringid(11609969,1))  --"自己场上1张「DD」卡回到手卡/自己卡组1张「契约书」卡加入手卡"
	-- 若仅选项1可用，则选择选项1（op=0）。
	elseif b1 then op=Duel.SelectOption(tp,aux.Stringid(11609969,0))  --"自己场上1张「DD」卡回到手卡"
	-- 若仅选项2可用，则选择选项2（op=1）。
	else op=Duel.SelectOption(tp,aux.Stringid(11609969,1))+1 end  --"自己卡组1张「契约书」卡加入手卡"
	e:SetLabel(op)
	if op==0 then
		e:SetCategory(CATEGORY_TOHAND)
		e:SetProperty(EFFECT_FLAG_CARD_TARGET+EFFECT_FLAG_DAMAGE_STEP+EFFECT_FLAG_DELAY)
		-- 向玩家 tp 发出“请选择要返回手牌的卡”的选择提示。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RTOHAND)  --"请选择要返回手牌的卡"
		-- 让玩家 tp 从自己场上除自身以外选择1张表侧「DD」卡作为对象。
		local g=Duel.SelectTarget(tp,c11609969.filter1,tp,LOCATION_ONFIELD,0,1,1,e:GetHandler())
		-- 设置当前连锁的返回手卡操作信息，对象为选中的卡 g。
		Duel.SetOperationInfo(0,CATEGORY_TOHAND,g,1,0,0)
	else
		e:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH)
		e:SetProperty(EFFECT_FLAG_DAMAGE_STEP+EFFECT_FLAG_DELAY)
		-- 设置当前连锁的检索加入手卡操作信息（从 tp 卡组把1张卡加入手卡）。
		Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
	end
end
-- 怪兽效果的处理：根据所选分支，将对象「DD」卡返回手卡并确认，或从卡组检索1张「契约书」卡加入手卡并确认。
function c11609969.thop(e,tp,eg,ep,ev,re,r,rp)
	if e:GetLabel()==0 then
		-- 获取当前连锁的对象卡 tc。
		local tc=Duel.GetFirstTarget()
		if tc:IsRelateToEffect(e) then
			-- 将对象卡 tc 以效果原因返回其持有者的手卡。
			Duel.SendtoHand(tc,nil,REASON_EFFECT)
			-- 向对方玩家展示返回手卡的卡 tc。
			Duel.ConfirmCards(1-tp,tc)
		end
	else
		-- 向玩家 tp 发出“请选择要加入手牌的卡”的选择提示。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
		-- 让玩家 tp 从自己卡组选择1张「契约书」卡。
		local g=Duel.SelectMatchingCard(tp,c11609969.filter2,tp,LOCATION_DECK,0,1,1,nil)
		if g:GetCount()>0 then
			-- 将选中的「契约书」卡以效果原因加入手卡。
			Duel.SendtoHand(g,nil,REASON_EFFECT)
			-- 向对方玩家展示加入手卡的「契约书」卡 g。
			Duel.ConfirmCards(1-tp,g)
		end
	end
end
