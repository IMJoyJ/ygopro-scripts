--クロス・デバッガー
-- 效果：
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：自己场上有连接怪兽2只以上存在的场合才能发动。这张卡从手卡特殊召唤。
-- ②：自己和对方的连接怪兽之间进行战斗的伤害计算时，把墓地的这张卡除外，以自己墓地1只连接怪兽为对象才能发动。那只进行战斗的自己怪兽的攻击力直到回合结束时上升作为对象的怪兽的攻击力数值，不会被那次战斗破坏。
function c9097866.initial_effect(c)
	-- 这个卡名的①②的效果1回合各能使用1次。①：自己场上有连接怪兽2只以上存在的场合才能发动。这张卡从手卡特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(9097866,0))  --"特殊召唤"
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_HAND)
	e1:SetCountLimit(1,9097866)
	e1:SetCondition(c9097866.spcon)
	e1:SetTarget(c9097866.sptg)
	e1:SetOperation(c9097866.spop)
	c:RegisterEffect(e1)
	-- ②：自己和对方的连接怪兽之间进行战斗的伤害计算时，把墓地的这张卡除外，以自己墓地1只连接怪兽为对象才能发动。（注：第18行SetDescription误用Stringid索引0，详见第18行诊断注释）
	local e2=Effect.CreateEffect(c)
	-- 【真实脚本缺陷 / YGO261】非克隆效果e2（②上升攻击力并避免战斗破坏）与e1（①特殊召唤）共用了aux.Stringid(9097866,0)，导致客户端提示发动②效果时错误显示为“特殊召唤”；CDB存在未引用文本槽idx=1（str2='上升攻击力并避免战斗破坏'），疑似复制效果时忘记递增索引。正确思路：改为aux.Stringid(9097866,1)。
	e2:SetDescription(aux.Stringid(9097866,0))  --"特殊召唤"
	e2:SetCategory(CATEGORY_ATKCHANGE)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_PRE_DAMAGE_CALCULATE)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetCountLimit(1,9097867)
	e2:SetCondition(c9097866.atkcon)
	-- 设置发动②效果的代价：将墓地中的这张卡除外（使用aux.bfgcost快捷函数）。
	e2:SetCost(aux.bfgcost)
	e2:SetTarget(c9097866.atktg)
	e2:SetOperation(c9097866.atkop)
	c:RegisterEffect(e2)
end
-- 定义筛选函数cfilter：判断卡片是否为表侧表示的连接怪兽。
function c9097866.cfilter(c)
	return c:IsFaceup() and c:IsType(TYPE_LINK)
end
-- 定义①效果的发动条件spcon：检查自己怪兽区域是否存在至少2只表侧表示的连接怪兽。
function c9097866.spcon(e,tp,eg,ep,ev,re,r,rp)
	-- 检查自己怪兽区域内是否存在至少2只符合cfilter条件（表侧表示的连接怪兽）的卡片。
	return Duel.IsExistingMatchingCard(c9097866.cfilter,tp,LOCATION_MZONE,0,2,nil)
end
-- 定义①效果的目标检查sptg：确认自己怪兽区域有空位且这张卡能从手卡被特殊召唤。
function c9097866.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动条件检查：确认自己怪兽区域的可用空位数大于0。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,false,false) end
	-- 设置本次连锁的操作信息：预计特殊召唤这张卡本身（数量1）。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
end
-- 定义①效果的处理函数spop：若这张卡仍与本效果相关联，则将其以表侧表示特殊召唤到自己场上。
function c9097866.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) then return end
	-- 将这张卡以表侧表示特殊召唤到自己场上（无视条件=false，无视苏生限制=false）。
	Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)
end
-- 定义②效果的发动条件atkcon：获取本次战斗的攻击怪兽与被攻击怪兽，若攻击方属于对方则交换变量使a为自己怪兽、d为对方怪兽，将a存入LabelObject，并检查双方均存在、与本次战斗关联且均为连接怪兽。
function c9097866.atkcon(e,tp,eg,ep,ev,re,r,rp)
	-- 获取此次战斗中发动攻击的怪兽卡。
	local a=Duel.GetAttacker()
	-- 获取此次战斗中被攻击的怪兽卡。
	local d=Duel.GetAttackTarget()
	if a:IsControler(1-tp) then a,d=d,a end
	e:SetLabelObject(a)
	return a and d and a:IsRelateToBattle() and d:IsRelateToBattle() and a:IsType(TYPE_LINK) and d:IsType(TYPE_LINK)
end
-- 定义②效果的对象筛选函数atkfilter：判断卡片是否为连接怪兽且攻击力为0以上。
function c9097866.atkfilter(c)
	return c:IsType(TYPE_LINK) and c:IsAttackAbove(0)
end
-- 定义②效果的目标选择函数atktg：检查并选择自己墓地1只符合atkfilter条件的连接怪兽作为效果对象（检查阶段排除作为代价除外的自身）。
function c9097866.atktg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_GRAVE) and chkc:IsControler(tp) and c9097866.atkfilter(chkc) end
	-- 发动条件检查：确认自己墓地存在至少1只除自身外符合atkfilter条件的连接怪兽可成为效果对象。
	if chk==0 then return Duel.IsExistingTarget(c9097866.atkfilter,tp,LOCATION_GRAVE,0,1,e:GetHandler()) end
	-- 向控制者发送选择提示信息：“请选择效果的对象”。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)  --"请选择效果的对象"
	-- 让控制者从自己墓地选择1只符合atkfilter条件的连接怪兽并设为当前连锁的效果对象。
	Duel.SelectTarget(tp,c9097866.atkfilter,tp,LOCATION_GRAVE,0,1,1,nil)
end
-- 定义②效果的处理函数atkop：获取先前保存的自己战斗怪兽a与所选墓地对象tc；若a仍为表侧表示且与战斗关联、且tc仍与本效果关联，则给a注册攻击力上升与免战破两个单卡效果。
function c9097866.atkop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local a=e:GetLabelObject()
	-- 获取当前连锁指定的唯一对象卡（即自己墓地被选为对象的那只连接怪兽）。
	local tc=Duel.GetFirstTarget()
	if a:IsFaceup() and a:IsRelateToBattle() and tc:IsRelateToEffect(e) then
		-- 那只进行战斗的自己怪兽的攻击力直到回合结束时上升作为对象的怪兽的攻击力数值，
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_UPDATE_ATTACK)
		e1:SetValue(tc:GetAttack())
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		a:RegisterEffect(e1)
		-- 不会被那次战斗破坏。
		local e2=Effect.CreateEffect(c)
		e2:SetType(EFFECT_TYPE_SINGLE)
		e2:SetCode(EFFECT_INDESTRUCTABLE_BATTLE)
		e2:SetValue(1)
		e2:SetReset(RESET_PHASE+PHASE_DAMAGE)
		a:RegisterEffect(e2)
	end
end
