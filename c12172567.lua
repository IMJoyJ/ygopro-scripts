--マインド・キャスリン
-- 效果：
-- 调整＋调整以外的怪兽1只以上
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：以对方场上1只表侧表示怪兽为对象才能发动。那只怪兽和这张卡的控制权交换。
-- ②：同调召唤的这张卡被送去墓地的场合，以自己以及对方场上的表侧表示怪兽各1只为对象才能发动。那2只怪兽的控制权交换。
local s,id,o=GetID()
-- 注册卡片初始化效果：添加同调召唤手续与苏生限制，并注册①②两个效果。
function s.initial_effect(c)
	-- 指定同调召唤素材为调整1只＋调整以外的怪兽1只以上。
	aux.AddSynchroProcedure(c,nil,aux.NonTuner(nil),1)
	c:EnableReviveLimit()
	-- ①：以对方场上1只表侧表示怪兽为对象才能发动。那只怪兽和这张卡的控制权交换。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))  --"控制权交换"
	e1:SetCategory(CATEGORY_CONTROL)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(1,id)
	e1:SetTarget(s.target)
	e1:SetOperation(s.operation)
	c:RegisterEffect(e1)
	-- ②：同调召唤的这张卡被送去墓地的场合，以自己以及对方场上的表侧表示怪兽各1只为对象才能发动。那2只怪兽的控制权交换。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))  --"控制权交换"
	e2:SetCategory(CATEGORY_CONTROL)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e2:SetProperty(EFFECT_FLAG_DELAY+EFFECT_FLAG_CARD_TARGET)
	e2:SetCode(EVENT_TO_GRAVE)
	e2:SetCountLimit(1,id+o)
	e2:SetCondition(s.ctcon)
	e2:SetTarget(s.cttg)
	e2:SetOperation(s.ctop)
	c:RegisterEffect(e2)
end
-- 过滤函数：判断对方怪兽是否为表侧表示、可改变控制权且自身控制者腾出该怪兽后仍有可用怪兽区格子。
function s.swapfilter(c)
	local tp=c:GetControler()
	-- 校验卡片可改变控制权、其控制者腾出该卡后怪兽区仍有空位（LOCATION_REASON_CONTROL）且为表侧表示。
	return c:IsAbleToChangeControler() and Duel.GetMZoneCount(tp,c,tp,LOCATION_REASON_CONTROL)>0 and c:IsFaceup()
end
-- ①效果的对象检测与选择函数（注：第38行chkc分支缺少IsLocation(LOCATION_MZONE)限定，见第38行诊断）。
function s.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 【脚本缺陷/YGO304】对象转移校验缺少位置限定（chkc:IsLocation(LOCATION_MZONE)），与下方IsExistingTarget限定的对方怪兽区不一致；因swapfilter未检查LOCATION_MZONE，暗迁士等转移对象效果可能将对象非法转至对方魔陷区等其他表侧区域，应补上chkc:IsLocation(LOCATION_MZONE)。
	if chkc then return chkc:IsControler(1-tp) and s.swapfilter(chkc) end
	if chk==0 then return e:GetHandler():IsAbleToChangeControler()
		-- 检查自己腾出这张卡后怪兽区仍有可用格子以接收控制权。
		and Duel.GetMZoneCount(tp,e:GetHandler(),tp,LOCATION_REASON_CONTROL)>0
		-- 检查对方怪兽区至少存在1只满足swapfilter条件的可取对象怪兽。
		and Duel.IsExistingTarget(s.swapfilter,tp,0,LOCATION_MZONE,1,nil) end
	-- 向自己玩家发送提示：请选择要改变控制权的怪兽。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_CONTROL)  --"请选择要改变控制权的怪兽"
	-- 让自己在对方怪兽区选择1只满足swapfilter的怪兽作为对象。
	local mon=Duel.SelectTarget(tp,s.swapfilter,tp,0,LOCATION_MZONE,1,1,nil)
	mon:AddCard(e:GetHandler())
	-- 设置操作信息：包含这张卡与对象怪兽共2张卡的CATEGORY_CONTROL（改变控制权）。
	Duel.SetOperationInfo(0,CATEGORY_CONTROL,mon,2,0,0)
end
-- ①效果的处理函数：若这张卡与对象怪兽均仍与效果关联，则交换两者的控制权。
function s.operation(e,tp,eg,ep,ev,re,r,rp)
	-- 获取本次连锁指定的对象怪兽。
	local tc=Duel.GetFirstTarget()
	local c=e:GetHandler()
	if c:IsRelateToEffect(e) and tc and tc:IsRelateToEffect(e) then
		-- 交换这张卡与对象怪兽的控制权。
		Duel.SwapControl(c,tc)
	end
end
-- ②效果的发动条件：检查这张卡此前是否在怪兽区且是以同调召唤方式出场的。
function s.ctcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return c:IsPreviousLocation(LOCATION_MZONE) and c:IsSummonType(SUMMON_TYPE_SYNCHRO)
end
-- 过滤函数：判断怪兽是否为表侧表示、可改变控制权且控制者腾出该卡后仍有可用怪兽区格子。
function s.ctfilter(c)
	local tp=c:GetControler()
	-- 校验卡片可改变控制权、其控制者腾出该卡后怪兽区仍有空位且为表侧表示。
	return c:IsAbleToChangeControler() and Duel.GetMZoneCount(tp,c,tp,LOCATION_REASON_CONTROL)>0 and c:IsFaceup()
end
-- ②效果的对象检测与选择函数：禁止转移对象（chkc返回false），检查自己与对方怪兽区各存在至少1只满足ctfilter的对象。
function s.cttg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return false end
	-- 检查对方怪兽区是否存在至少1只满足ctfilter的可取对象怪兽。
	if chk==0 then return Duel.IsExistingTarget(s.ctfilter,tp,0,LOCATION_MZONE,1,nil)
		-- 检查自己怪兽区是否存在至少1只满足ctfilter的可取对象怪兽。
		and Duel.IsExistingTarget(s.ctfilter,tp,LOCATION_MZONE,0,1,nil) end
	-- 向自己玩家发送提示：请选择要改变控制权的怪兽。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_CONTROL)  --"请选择要改变控制权的怪兽"
	-- 让自己在对方怪兽区选择1只满足ctfilter的怪兽作为对象。
	local g1=Duel.SelectTarget(tp,s.ctfilter,tp,0,LOCATION_MZONE,1,1,nil)
	-- 向自己玩家发送提示：请选择要改变控制权的怪兽。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_CONTROL)  --"请选择要改变控制权的怪兽"
	-- 让自己在自己怪兽区选择1只满足ctfilter的怪兽作为对象。
	local g2=Duel.SelectTarget(tp,s.ctfilter,tp,LOCATION_MZONE,0,1,1,nil)
	g1:Merge(g2)
	-- 设置操作信息：合并后的2只对象怪兽均属于CATEGORY_CONTROL（改变控制权）。
	Duel.SetOperationInfo(0,CATEGORY_CONTROL,g1,2,0,0)
end
-- ②效果的处理函数：取得2只对象怪兽，若均仍与效果关联则交换它们的控制权。
function s.ctop(e,tp,eg,ep,ev,re,r,rp)
	-- 从当前连锁信息中获取所有指定的对象卡片组。
	local g=Duel.GetChainInfo(0,CHAININFO_TARGET_CARDS)
	local a=g:GetFirst()
	local b=g:GetNext()
	if a:IsRelateToEffect(e) and b:IsRelateToEffect(e) then
		-- 交换所选2只对象怪兽的控制权。
		Duel.SwapControl(a,b)
	end
end
