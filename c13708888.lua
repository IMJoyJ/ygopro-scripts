--E-HERO ネオス・ロード
-- 效果：
-- 「元素英雄 新宇侠」（或者有那个卡名记述的融合怪兽）＋场上的效果怪兽
-- 这张卡用「暗黑融合」的效果才能特殊召唤。这个卡名的①的效果1回合只能使用1次。
-- ①：这张卡特殊召唤的场合或者这张卡在怪兽区域存在的状态有怪兽被送去对方墓地的场合，以对方场上1只表侧表示怪兽为对象才能发动。得到那只怪兽的控制权。
-- ②：场上的这张卡不会被战斗·效果破坏。
local s,id,o=GetID()
-- 初始化「邪心英雄 新宇支配者」的卡名记述、融合召唤手续、苏生限制及全部效果（注意第55行s.matfilter1的IsType存在YGO318问题，应改用IsFusionType）
function s.initial_effect(c)
	-- 声明本卡效果文本中记载了「暗黑融合」(94820406)与「元素英雄 新宇侠」(89943723)的卡名
	aux.AddCodeList(c,94820406,89943723)
	-- 声明本卡融合素材中记载了「元素英雄 新宇侠」(89943723)的卡名
	aux.AddMaterialCodeList(c,89943723)
	-- 设置融合召唤手续：1只「元素英雄 新宇侠」或满足s.matfilter1的有该卡名记述的融合怪兽，加上1只满足s.matfilter2的场上效果怪兽，允许使用融合替代素材与简易融合等规则
	aux.AddFusionProcCodeFun(c,{89943723,s.matfilter1},s.matfilter2,1,true,true)
	c:EnableReviveLimit()
	-- 这张卡用「暗黑融合」的效果才能特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e1:SetCode(EFFECT_SPSUMMON_CONDITION)
	-- 设置特殊召唤条件值为aux.DarkFusionLimit，限定只能通过「暗黑融合」或其对应效果（含霸王城等）特殊召唤
	e1:SetValue(aux.DarkFusionLimit)
	c:RegisterEffect(e1)
	-- ①：这张卡特殊召唤的场合，以对方场上1只表侧表示怪兽为对象才能发动。得到那只怪兽的控制权。（与e3共用1回合1次的使用限制）
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,0))  --"获取控制权"
	e2:SetCategory(CATEGORY_CONTROL)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_SPSUMMON_SUCCESS)
	e2:SetProperty(EFFECT_FLAG_DELAY+EFFECT_FLAG_CARD_TARGET)
	e2:SetCountLimit(1,id)
	e2:SetTarget(s.contg)
	e2:SetOperation(s.conop)
	c:RegisterEffect(e2)
	-- ①：这张卡在怪兽区域存在的状态有怪兽被送去对方墓地的场合，以对方场上1只表侧表示怪兽为对象才能发动。得到那只怪兽的控制权。（与e2共用1回合1次的使用限制）
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,0))  --"获取控制权"
	e3:SetCategory(CATEGORY_CONTROL)
	e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e3:SetCode(EVENT_TO_GRAVE)
	e3:SetRange(LOCATION_MZONE)
	e3:SetProperty(EFFECT_FLAG_DELAY+EFFECT_FLAG_CARD_TARGET+EFFECT_FLAG_DAMAGE_STEP)
	e3:SetCountLimit(1,id)
	e3:SetCondition(s.concon)
	e3:SetTarget(s.contg)
	e3:SetOperation(s.conop)
	c:RegisterEffect(e3)
	-- ②：场上的这张卡不会被战斗·效果破坏。（e4注册不被战斗破坏，e5克隆为不被效果破坏）
	local e4=Effect.CreateEffect(c)
	e4:SetType(EFFECT_TYPE_SINGLE)
	e4:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e4:SetRange(LOCATION_MZONE)
	e4:SetCode(EFFECT_INDESTRUCTABLE_BATTLE)
	e4:SetValue(1)
	c:RegisterEffect(e4)
	local e5=e4:Clone()
	e5:SetCode(EFFECT_INDESTRUCTABLE_EFFECT)
	c:RegisterEffect(e5)
end
s.dark_calling=true
s.material_setcode=0x8
-- 融合素材1的过滤函数：检查卡片是否记载了「元素英雄 新宇侠」且为融合怪兽【缺陷提示：函数内IsType应改用IsFusionType】
function s.matfilter1(c)
	-- 检查卡片是否记载了「元素英雄 新宇侠」(89943723)且具有融合怪兽类型。【真实脚本缺陷/YGO318】融合素材过滤使用了通用谓词IsType(TYPE_FUSION)而非素材专用接口IsFusionType(TYPE_FUSION)（对比第58行s.matfilter2已正确使用IsFusionType）；若卡片受到追加融合素材类型效果影响，可能判定失真，应改用c:IsFusionType(TYPE_FUSION)
	return aux.IsCodeListed(c,89943723) and c:IsType(TYPE_FUSION)
end
-- 融合素材2的过滤函数：检查卡片作为融合素材时是否属于效果怪兽且位于场上
function s.matfilter2(c)
	return c:IsFusionType(TYPE_EFFECT) and c:IsLocation(LOCATION_ONFIELD)
end
-- 触发检测过滤函数：判断送去墓地的卡是否是对方控制的怪兽
function s.cfilter(c,tp)
	return c:IsType(TYPE_MONSTER) and c:IsControler(1-tp)
end
-- ①效果（墓地触发）的发动条件：检查事件卡片组eg中是否存在至少1只对方控制的怪兽
function s.concon(e,tp,eg,ep,ev,re,r,rp)
	return eg:IsExists(s.cfilter,1,nil,tp)
end
-- 取对象过滤函数：检查怪兽是否表侧表示且控制权可以被改变
function s.confilter(c)
	return c:IsControlerCanBeChanged() and c:IsFaceup()
end
-- ①效果的发动对象校验与选择：校验并选择对方场上1只可以变更控制权的表侧表示怪兽作为对象，并登记CATEGORY_CONTROL操作信息
function s.contg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(1-tp) and s.confilter(chkc) end
	-- 发动条件检查：确认对方场上存在至少1只可以变更控制权的表侧表示怪兽
	if chk==0 then return Duel.IsExistingTarget(s.confilter,tp,0,LOCATION_MZONE,1,nil) end
	-- 向发动玩家发送选择提示信息：请选择要改变控制权的怪兽
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_CONTROL)  --"请选择要改变控制权的怪兽"
	-- 让发动玩家从对方怪兽区域选择1只符合s.confilter条件的怪兽作为效果对象
	local g=Duel.SelectTarget(tp,s.confilter,tp,0,LOCATION_MZONE,1,1,nil)
	-- 设置当前连锁的操作信息：将会改变对象怪兽g（1只）的控制权
	Duel.SetOperationInfo(0,CATEGORY_CONTROL,g,1,0,0)
end
-- ①效果的处理函数：若对象怪兽仍为怪兽且与本效果保持联系，则取得其控制权
function s.conop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取本效果在发动时所选取的对象怪兽
	local tc=Duel.GetFirstTarget()
	if tc:IsType(TYPE_MONSTER) and tc:IsRelateToEffect(e) then
		-- 让发动玩家得到对象怪兽的控制权
		Duel.GetControl(tc,tp)
	end
end
