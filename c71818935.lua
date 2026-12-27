--閉ザサレシ天ノ月
-- 效果：
-- 效果怪兽2只
-- 这个卡名的效果1回合只能使用1次。
-- ①：以这张卡所连接区1只对方的表侧表示怪兽为对象才能发动。这个回合，自己用自己场上的这张卡为素材把连接5怪兽连接召唤的场合，作为对象的对方怪兽也能作为连接素材。
local s,id,o=GetID()
-- 初始化卡片效果：设置苏生限制、注册连接召唤手续（注：第9行存在 YGO318 缺陷，Card.IsType 应改用 Card.IsLinkType）及①效果
function s.initial_effect(c)
	c:EnableReviveLimit()
	-- 注册连接召唤手续：效果怪兽2只。【静态诊断 YGO318 / 真实脚本缺陷】此处使用了通用谓词 Card.IsType 而非素材专用接口 Card.IsLinkType；ocgcore 中 IsLinkType 调用 get_link_type() 以兼容改变/追加连接素材类型的效果，应改为 aux.AddLinkProcedure(c,aux.FilterBoolFunction(Card.IsLinkType,TYPE_EFFECT),2,2)
	aux.AddLinkProcedure(c,aux.FilterBoolFunction(Card.IsType,TYPE_EFFECT),2,2)
	-- 「这个卡名的效果1回合只能使用1次。①：以这张卡所连接区1只对方的表侧表示怪兽为对象才能发动。」
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_MZONE)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCountLimit(1,id)
	e1:SetTarget(s.lmtg)
	e1:SetOperation(s.lmop)
	c:RegisterEffect(e1)
end
-- 过滤函数：筛选表侧表示且处于传入连接区卡片组 lg 中的怪兽
function s.filter(c,lg)
	return c:IsFaceup() and lg:IsContains(c)
end
-- ①效果取对象及对象转移校验函数：检查并选择这张卡所连接区1只对方的表侧表示怪兽为对象
function s.lmtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	local lg=e:GetHandler():GetLinkedGroup()
	if chkc then return chkc:IsControler(1-tp) and chkc:IsLocation(LOCATION_MZONE) and s.filter(chkc,lg) end
	-- 发动条件检查：确认对方怪兽区存在至少1只在本卡所连接区的表侧表示怪兽可作为对象
	if chk==0 then return Duel.IsExistingTarget(s.filter,tp,0,LOCATION_MZONE,1,nil,lg) end
	-- 提示玩家选择效果的对象
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)  --"请选择效果的对象"
	-- 让玩家从对方怪兽区选择1只满足条件的表侧表示怪兽并设为效果对象
	local g=Duel.SelectTarget(tp,s.filter,tp,0,LOCATION_MZONE,1,1,nil,lg)
end
-- ①效果处理函数：若对象仍与效果关联，为自身登记 fid 标识并赋予对象怪兽可作为连接5怪兽素材的持续效果
function s.lmop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取发动时指定的对象怪兽 tc
	local tc=Duel.GetFirstTarget()
	local c=e:GetHandler()
	if tc and tc:IsRelateToEffect(e) then
		local fid=c:GetFieldID()
		c:RegisterFlagEffect(id,RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END,0,1,fid)
		-- 「这个回合，自己用自己场上的这张卡为素材把连接5怪兽连接召唤的场合，作为对象的对方怪兽也能作为连接素材。」
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
		e1:SetCode(EFFECT_EXTRA_LINK_MATERIAL)
		e1:SetRange(LOCATION_MZONE)
		e1:SetLabelObject(c)
		e1:SetLabel(fid)
		e1:SetCondition(s.mcon)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		e1:SetValue(s.matval)
		tc:RegisterEffect(e1)
	end
end
-- 额外连接素材适用条件函数：确认对象怪兽的控制者仍为本卡持有控制者的对方
function s.mcon(e)
	local tp=e:GetOwner():GetControler()
	return e:GetHandler():IsControler(1-tp)
end
-- 额外连接素材数值判定函数：仅当要连接召唤的是连接5怪兽、且本卡仍保留对应 fid 标识时允许作为素材，并要求素材组包含本卡（ct）
function s.matval(e,lc,mg,c,tp)
	local ct=e:GetLabelObject()
	local fid=e:GetLabel()
	if not lc:IsLink(5) or ct:GetFlagEffectLabel(id)~=fid then return false,nil end
	return true,not mg or mg:IsContains(ct)
end
